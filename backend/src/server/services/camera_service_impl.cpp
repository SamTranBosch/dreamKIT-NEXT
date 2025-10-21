/**
 * @file camera_service_impl.cpp
 * @brief Camera Service implementation with V4L2 and Mock HAL support
 */

#include "camera_service_impl.h"
#include "../../utils/logger.h"
#include "../../hal/camera/camera_interface.h"
#include "../../hal/camera/v4l2_camera.h"
#include "../../hal/camera/mock_camera.h"
#include <chrono>
#include <iostream>

namespace dreamkit {
namespace server {

CameraService::CameraService() {
    LOG_INFO("CameraService created");
}

CameraService::~CameraService() {
    Shutdown();
    LOG_INFO("CameraService destroyed");
}

bool CameraService::Initialize(const std::string& hal_mode) {
    LOG_INFO("CameraService initializing with HAL mode: {}", hal_mode);

    try {
        if (hal_mode == "mock") {
            camera_hal_ = std::make_unique<hal::MockCamera>();
        } else if (hal_mode == "v4l2") {
            camera_hal_ = std::make_unique<hal::V4L2Camera>();
        } else {
            LOG_ERROR("Unknown HAL mode: {}", hal_mode);
            return false;
        }

        if (!camera_hal_->Initialize()) {
            LOG_ERROR("Failed to initialize camera HAL");
            camera_hal_.reset();
            return false;
        }

        is_initialized_ = true;
        LOG_INFO("CameraService initialized successfully");
        return true;

    } catch (const std::exception& e) {
        LOG_ERROR("Exception during CameraService initialization: {}", e.what());
        return false;
    }
}

void CameraService::Shutdown() {
    LOG_INFO("CameraService shutting down");

    StopStreaming();

    if (camera_hal_) {
        camera_hal_->Shutdown();
        camera_hal_.reset();
    }

    is_initialized_ = false;
    LOG_INFO("CameraService shutdown complete");
}

std::vector<std::map<std::string, std::string>> CameraService::GetCameras() {
    LOG_DEBUG("GetCameras called");

    if (!is_initialized_ || !camera_hal_) {
        LOG_WARN("CameraService not initialized, returning empty camera list");
        return {};
    }

    auto cameras = camera_hal_->GetAvailableCameras();
    LOG_INFO("Found {} cameras", cameras.size());

    for (const auto& camera : cameras) {
        LOG_INFO("  - Camera: id={}, name={}, path={}", camera.at("id"), camera.at("name"), camera.at("device_path"));
    }

    return cameras;
}

bool CameraService::ConfigureCamera(const std::string& camera_id, int width, int height, int fps, const std::string& format) {
    LOG_INFO("ConfigureCamera called - camera_id: {}, width: {}, height: {}, fps: {}, format: {}",
             camera_id, width, height, fps, format);

    if (!is_initialized_ || !camera_hal_) {
        LOG_ERROR("CameraService not initialized");
        return false;
    }

    try {
        bool success = camera_hal_->ConfigureCamera(camera_id, width, height, fps, format);

        if (success) {
            LOG_INFO("Camera configuration successful");
        } else {
            LOG_ERROR("Camera configuration failed");
        }

        return success;

    } catch (const std::exception& e) {
        LOG_ERROR("Exception during camera configuration: {}", e.what());
        return false;
    }
}

bool CameraService::StartStreaming(const std::string& camera_id, const std::string& quality) {
    LOG_INFO("StartStreaming called - camera_id: {}, quality: {}", camera_id, quality);

    if (!is_initialized_ || !camera_hal_) {
        LOG_ERROR("CameraService not initialized");
        return false;
    }

    if (is_streaming_) {
        LOG_WARN("Streaming already active, stopping previous stream");
        StopStreaming();
    }

    try {
        current_camera_id_ = camera_id;
        current_quality_ = quality;
        is_streaming_ = true;
        streaming_stop_requested_ = false;

        // Start the streaming thread
        streaming_thread_ = std::thread(&CameraService::StreamingThreadFunc, this);
        LOG_INFO("Streaming thread started");

        return true;

    } catch (const std::exception& e) {
        LOG_ERROR("Exception during StartStreaming: {}", e.what());
        is_streaming_ = false;
        return false;
    }
}

void CameraService::StopStreaming() {
    if (!is_streaming_) {
        return;
    }

    LOG_INFO("Stopping video stream");

    streaming_stop_requested_ = true;
    is_streaming_ = false;

    if (streaming_thread_.joinable()) {
        streaming_thread_.join();
        LOG_INFO("Streaming thread stopped");
    }

    // Clear the frame queue
    {
        std::lock_guard<std::mutex> lock(frame_queue_mutex_);
        while (!frame_queue_.empty()) {
            frame_queue_.pop();
        }
    }
}

std::shared_ptr<hal::VideoFrameData> CameraService::GetNextFrame() {
    std::unique_lock<std::mutex> lock(frame_queue_mutex_);

    // Wait for a frame with timeout
    if (frame_queue_cv_.wait_for(lock, std::chrono::milliseconds(100)) == std::cv_status::timeout) {
        return nullptr;
    }

    if (frame_queue_.empty()) {
        return nullptr;
    }

    auto frame = frame_queue_.front();
    frame_queue_.pop();
    return frame;
}

void CameraService::StreamingThreadFunc() {
    LOG_INFO("Streaming thread started for camera: {}", current_camera_id_);

    try {
        while (!streaming_stop_requested_) {
            auto frame = camera_hal_->CaptureFrame(current_camera_id_, current_quality_);

            if (!frame) {
                LOG_DEBUG("No frame captured, retrying...");
                std::this_thread::sleep_for(std::chrono::milliseconds(10));
                continue;
            }

            // Add frame to queue
            {
                std::lock_guard<std::mutex> lock(frame_queue_mutex_);

                if (frame_queue_.size() >= MAX_QUEUE_SIZE) {
                    LOG_DEBUG("Frame queue full, dropping oldest frame");
                    frame_queue_.pop();
                }

                frame_queue_.push(frame);
                frame_queue_cv_.notify_one();
            }

            // Frame rate control
            std::this_thread::sleep_for(std::chrono::milliseconds(33)); // ~30 FPS
        }

    } catch (const std::exception& e) {
        LOG_ERROR("Exception in streaming thread: {}", e.what());
    }

    LOG_INFO("Streaming thread ended");
}

} // namespace server
} // namespace dreamkit
