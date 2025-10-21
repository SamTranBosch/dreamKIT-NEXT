/**
 * @file mock_camera.cpp
 * @brief Mock camera implementation for testing
 */

#include "mock_camera.h"
#include "../../utils/logger.h"
#include <chrono>
#include <cmath>

namespace dreamkit {
namespace hal {

MockCamera::MockCamera() {
    LOG_INFO("MockCamera created");
}

MockCamera::~MockCamera() {
    Shutdown();
}

bool MockCamera::Initialize() {
    LOG_INFO("MockCamera initializing");

    try {
        frame_count_ = 0;
        initialized_ = true;
        LOG_INFO("MockCamera initialized successfully");
        return true;

    } catch (const std::exception& e) {
        LOG_ERROR("Exception during MockCamera initialization: {}", e.what());
        return false;
    }
}

void MockCamera::Shutdown() {
    LOG_INFO("MockCamera shutting down");
    initialized_ = false;
    LOG_INFO("MockCamera shutdown complete");
}

std::vector<std::map<std::string, std::string>> MockCamera::GetAvailableCameras() {
    std::vector<std::map<std::string, std::string>> result;

    // Add mock cameras for testing
    std::map<std::string, std::string> reverse{
        {"id", "reverse"},
        {"name", "Mock Reverse Camera"},
        {"device_path", "/dev/mock_reverse"}
    };
    result.push_back(reverse);

    std::map<std::string, std::string> front{
        {"id", "front"},
        {"name", "Mock Front Camera"},
        {"device_path", "/dev/mock_front"}
    };
    result.push_back(front);

    std::map<std::string, std::string> left{
        {"id", "left"},
        {"name", "Mock Left Side Camera"},
        {"device_path", "/dev/mock_left"}
    };
    result.push_back(left);

    std::map<std::string, std::string> right{
        {"id", "right"},
        {"name", "Mock Right Side Camera"},
        {"device_path", "/dev/mock_right"}
    };
    result.push_back(right);

    LOG_DEBUG("GetAvailableCameras: returning {} mock cameras", result.size());
    return result;
}

bool MockCamera::ConfigureCamera(const std::string& camera_id, int width, int height, int fps, const std::string& format) {
    LOG_INFO("MockCamera configured: id={}, {}x{}, {}fps, format={}", camera_id, width, height, fps, format);
    return true;
}

std::shared_ptr<VideoFrameData> MockCamera::CaptureFrame(const std::string& camera_id, const std::string& quality) {
    if (!initialized_) {
        LOG_ERROR("MockCamera not initialized");
        return nullptr;
    }

    // Determine resolution based on quality
    int width = 1920, height = 1080;
    if (quality == "low") {
        width = 640;
        height = 480;
    } else if (quality == "medium") {
        width = 1280;
        height = 720;
    }

    // Generate different patterns for different cameras
    std::shared_ptr<VideoFrameData> frame;
    if (camera_id == "reverse") {
        frame = CreateCheckerboardFrame(width, height);
    } else if (camera_id == "front") {
        frame = CreateGradientFrame(width, height);
    } else {
        frame = CreateMovingPatternFrame(width, height);
    }

    frame_count_++;
    LOG_DEBUG("MockCamera frame captured: camera_id={}, frame={}, size={}x{}", camera_id, frame_count_, width, height);

    return frame;
}

std::shared_ptr<VideoFrameData> MockCamera::CreateCheckerboardFrame(int width, int height) {
    auto frame = std::make_shared<VideoFrameData>();
    frame->width = width;
    frame->height = height;
    frame->format = "MJPEG";
    frame->timestamp_us = std::chrono::duration_cast<std::chrono::microseconds>(
        std::chrono::system_clock::now().time_since_epoch()
    ).count();

    // Create a checkerboard pattern
    size_t frame_size = width * height;
    frame->data.resize(frame_size);

    int checker_size = 32;  // 32x32 pixel squares
    for (int y = 0; y < height; ++y) {
        for (int x = 0; x < width; ++x) {
            int checker_x = x / checker_size;
            int checker_y = y / checker_size;
            uint8_t value = ((checker_x + checker_y) % 2 == 0) ? 255 : 0;
            frame->data[y * width + x] = value;
        }
    }

    return frame;
}

std::shared_ptr<VideoFrameData> MockCamera::CreateGradientFrame(int width, int height) {
    auto frame = std::make_shared<VideoFrameData>();
    frame->width = width;
    frame->height = height;
    frame->format = "MJPEG";
    frame->timestamp_us = std::chrono::duration_cast<std::chrono::microseconds>(
        std::chrono::system_clock::now().time_since_epoch()
    ).count();

    // Create a gradient from dark to light
    size_t frame_size = width * height;
    frame->data.resize(frame_size);

    for (int y = 0; y < height; ++y) {
        for (int x = 0; x < width; ++x) {
            uint8_t value = static_cast<uint8_t>((x * 255) / width);
            frame->data[y * width + x] = value;
        }
    }

    return frame;
}

std::shared_ptr<VideoFrameData> MockCamera::CreateMovingPatternFrame(int width, int height) {
    auto frame = std::make_shared<VideoFrameData>();
    frame->width = width;
    frame->height = height;
    frame->format = "MJPEG";
    frame->timestamp_us = std::chrono::duration_cast<std::chrono::microseconds>(
        std::chrono::system_clock::now().time_since_epoch()
    ).count();

    // Create a pattern that moves based on frame count
    size_t frame_size = width * height;
    frame->data.resize(frame_size);

    int offset = (frame_count_ * 5) % width;  // Move 5 pixels per frame

    for (int y = 0; y < height; ++y) {
        for (int x = 0; x < width; ++x) {
            // Create vertical stripes that move
            int stripe_x = (x + offset) % (width / 8);
            uint8_t value = (stripe_x < width / 16) ? 200 : 50;
            frame->data[y * width + x] = value;
        }
    }

    return frame;
}

} // namespace hal
} // namespace dreamkit
