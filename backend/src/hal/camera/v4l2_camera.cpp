/**
 * @file v4l2_camera.cpp
 * @brief V4L2 camera implementation
 */

#include "v4l2_camera.h"
#include "../../utils/logger.h"
#include <filesystem>
#include <fstream>
#include <chrono>
#include <cstring>
#include <unistd.h>

namespace fs = std::filesystem;

namespace dreamkit {
namespace hal {

V4L2Camera::V4L2Camera() {
    LOG_INFO("V4L2Camera created");
}

V4L2Camera::~V4L2Camera() {
    Shutdown();
}

bool V4L2Camera::Initialize() {
    LOG_INFO("V4L2Camera initializing");

    try {
        EnumerateCameras();

        if (cameras_.empty()) {
            LOG_WARN("No V4L2 cameras found in /dev/video*");
            // This is OK - we'll generate test frames instead
        } else {
            LOG_INFO("Found {} V4L2 cameras", cameras_.size());
        }

        initialized_ = true;
        LOG_INFO("V4L2Camera initialized successfully");
        return true;

    } catch (const std::exception& e) {
        LOG_ERROR("Exception during V4L2Camera initialization: {}", e.what());
        return false;
    }
}

void V4L2Camera::Shutdown() {
    LOG_INFO("V4L2Camera shutting down");

    // Close all camera file descriptors
    for (auto& [id, camera] : cameras_) {
        if (camera.fd >= 0) {
            close(camera.fd);
            camera.fd = -1;
        }
    }

    cameras_.clear();
    initialized_ = false;
    LOG_INFO("V4L2Camera shutdown complete");
}

void V4L2Camera::EnumerateCameras() {
    LOG_DEBUG("Enumerating V4L2 cameras");

    cameras_.clear();
    int camera_count = 0;

    // Look for /dev/video* devices
    try {
        for (const auto& entry : fs::directory_iterator("/dev")) {
            std::string name = entry.path().filename().string();

            // Look for video devices
            if (name.compare(0, 5, "video") == 0) {
                std::string device_path = entry.path().string();
                std::string camera_id = "camera_" + std::to_string(camera_count);

                CameraDevice camera{
                    .id = camera_id,
                    .name = name,
                    .device_path = device_path,
                    .fd = -1,
                    .width = 1920,
                    .height = 1080,
                    .fps = 30,
                    .format = "MJPEG"
                };

                cameras_[camera_id] = camera;
                camera_count++;

                LOG_INFO("Found V4L2 device: {} -> {}", camera_id, device_path);
            }
        }
    } catch (const std::exception& e) {
        LOG_WARN("Error enumerating /dev directory: {}", e.what());
    }

    // Always add a mock reverse camera
    {
        std::string reverse_id = "reverse";
        CameraDevice camera{
            .id = reverse_id,
            .name = "Reverse Camera (Mock)",
            .device_path = "/dev/video_reverse",
            .fd = -1,
            .width = 1920,
            .height = 1080,
            .fps = 30,
            .format = "MJPEG"
        };
        cameras_[reverse_id] = camera;
        LOG_INFO("Added mock reverse camera: {}", reverse_id);
    }

    LOG_DEBUG("Camera enumeration complete: {} cameras found", cameras_.size());
}

std::vector<std::map<std::string, std::string>> V4L2Camera::GetAvailableCameras() {
    std::vector<std::map<std::string, std::string>> result;

    for (const auto& [id, camera] : cameras_) {
        std::map<std::string, std::string> info;
        info["id"] = camera.id;
        info["name"] = camera.name;
        info["device_path"] = camera.device_path;
        result.push_back(info);
    }

    LOG_DEBUG("GetAvailableCameras: returning {} cameras", result.size());
    return result;
}

bool V4L2Camera::ConfigureCamera(const std::string& camera_id, int width, int height, int fps, const std::string& format) {
    LOG_INFO("Configuring camera: id={}, {}x{}, {}fps, format={}", camera_id, width, height, fps, format);

    auto it = cameras_.find(camera_id);
    if (it == cameras_.end()) {
        LOG_ERROR("Camera not found: {}", camera_id);
        return false;
    }

    try {
        it->second.width = width;
        it->second.height = height;
        it->second.fps = fps;
        it->second.format = format;

        LOG_INFO("Camera configured successfully");
        return true;

    } catch (const std::exception& e) {
        LOG_ERROR("Exception during camera configuration: {}", e.what());
        return false;
    }
}

std::shared_ptr<VideoFrameData> V4L2Camera::CaptureFrame(const std::string& camera_id, const std::string& quality) {
    auto it = cameras_.find(camera_id);
    if (it == cameras_.end()) {
        LOG_WARN("Camera not found: {}", camera_id);
        return nullptr;
    }

    // Generate test frame (for demo/testing without real hardware)
    return GenerateTestFrame(camera_id, quality);
}

std::shared_ptr<VideoFrameData> V4L2Camera::GenerateTestFrame(const std::string& camera_id, const std::string& quality) {
    auto frame = std::make_shared<VideoFrameData>();

    int width = 1920, height = 1080;
    QualityToResolution(quality, width, height);

    frame->width = width;
    frame->height = height;
    frame->format = "MJPEG";
    frame->timestamp_us = std::chrono::duration_cast<std::chrono::microseconds>(
        std::chrono::system_clock::now().time_since_epoch()
    ).count();

    // Generate a simple test pattern (grayscale gradient)
    size_t frame_size = width * height;
    frame->data.resize(frame_size);

    for (size_t i = 0; i < frame_size; ++i) {
        frame->data[i] = static_cast<uint8_t>((i * 255) / frame_size);
    }

    return frame;
}

void V4L2Camera::QualityToResolution(const std::string& quality, int& width, int& height) {
    if (quality == "low") {
        width = 640;
        height = 480;
    } else if (quality == "medium") {
        width = 1280;
        height = 720;
    } else {
        width = 1920;
        height = 1080;
    }
}

} // namespace hal
} // namespace dreamkit
