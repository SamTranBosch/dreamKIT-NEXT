/**
 * @file test_real_camera.cpp
 * @brief Test program for real V4L2 camera device integration
 * @date 2025-10-21
 */

#include <iostream>
#include <memory>
#include <thread>
#include <chrono>
#include "server/services/camera_service_impl.h"
#include "hal/camera/v4l2_camera.h"
#include "hal/camera/mock_camera.h"
#include "utils/logger.h"

using namespace dreamkit;
using namespace dreamkit::server;

void test_v4l2_camera() {
    std::cout << "\n=== Testing V4L2 Camera with Real Device ===" << std::endl;

    // Create camera service with V4L2 HAL
    auto camera_service = std::make_unique<CameraService>();

    // Initialize with V4L2 mode
    std::cout << "\n[TEST 1] Initializing CameraService with V4L2 HAL..." << std::endl;
    bool init_success = camera_service->Initialize("v4l2");
    if (!init_success) {
        std::cerr << "❌ Failed to initialize camera service" << std::endl;
        std::cout << "\nℹ️  V4L2 device may not be available, falling back to mock camera test" << std::endl;
        return;
    }
    std::cout << "✅ CameraService initialized with V4L2 HAL" << std::endl;

    // Get available cameras
    std::cout << "\n[TEST 2] Enumerating available cameras..." << std::endl;
    auto cameras = camera_service->GetCameras();
    std::cout << "✅ Found " << cameras.size() << " camera(s):" << std::endl;

    for (const auto& cam : cameras) {
        std::cout << "  - ID: " << cam.at("id")
                  << ", Name: " << cam.at("name")
                  << ", Path: " << cam.at("device_path") << std::endl;
    }

    if (cameras.empty()) {
        std::cout << "⚠️  No cameras detected" << std::endl;
        return;
    }

    // Configure the first camera
    std::string camera_id = cameras[0].at("id");
    std::cout << "\n[TEST 3] Configuring camera: " << camera_id << std::endl;
    bool config_success = camera_service->ConfigureCamera(camera_id, 640, 480, 30, "MJPEG");
    if (config_success) {
        std::cout << "✅ Camera configured: 640x480@30fps MJPEG" << std::endl;
    } else {
        std::cout << "⚠️  Camera configuration failed, trying lower resolution..." << std::endl;
        config_success = camera_service->ConfigureCamera(camera_id, 320, 240, 15, "MJPEG");
        if (config_success) {
            std::cout << "✅ Camera configured: 320x240@15fps MJPEG" << std::endl;
        } else {
            std::cout << "❌ Failed to configure camera" << std::endl;
            return;
        }
    }

    // Start streaming
    std::cout << "\n[TEST 4] Starting camera stream..." << std::endl;
    bool stream_success = camera_service->StartStreaming(camera_id, "medium");
    if (!stream_success) {
        std::cout << "❌ Failed to start streaming" << std::endl;
        return;
    }
    std::cout << "✅ Camera streaming started" << std::endl;

    // Wait for frames to accumulate
    std::this_thread::sleep_for(std::chrono::milliseconds(500));

    // Capture some frames
    std::cout << "\n[TEST 5] Capturing frames from real camera..." << std::endl;
    int frame_count = 0;
    int max_frames = 5;

    for (int i = 0; i < max_frames; ++i) {
        auto frame = camera_service->GetNextFrame();
        if (frame) {
            frame_count++;
            std::cout << "  ✓ Frame " << frame_count << ": "
                      << frame->width << "x" << frame->height
                      << ", format=" << frame->format
                      << ", size=" << frame->data.size() << " bytes" << std::endl;
        } else {
            std::cout << "  ⚠️  No frame available (frame " << (i+1) << ")" << std::endl;
        }
        std::this_thread::sleep_for(std::chrono::milliseconds(100));
    }

    if (frame_count > 0) {
        std::cout << "\n✅ Successfully captured " << frame_count << " frames from real camera!" << std::endl;
    } else {
        std::cout << "\n⚠️  No frames captured - camera may not be streaming" << std::endl;
    }

    // Check streaming status
    std::cout << "\n[TEST 6] Checking streaming status..." << std::endl;
    bool is_streaming = camera_service->IsStreaming();
    std::cout << (is_streaming ? "✅" : "❌") << " Streaming status: "
              << (is_streaming ? "Active" : "Inactive") << std::endl;

    // Stop streaming
    std::cout << "\n[TEST 7] Stopping camera stream..." << std::endl;
    camera_service->StopStreaming();
    std::this_thread::sleep_for(std::chrono::milliseconds(100));

    is_streaming = camera_service->IsStreaming();
    std::cout << (is_streaming ? "❌" : "✅") << " Streaming stopped: "
              << (is_streaming ? "Still active" : "Inactive") << std::endl;

    std::cout << "\n[TEST 8] Shutting down camera service..." << std::endl;
    camera_service.reset();
    std::cout << "✅ Camera service shutdown complete" << std::endl;
}

void test_mock_camera() {
    std::cout << "\n=== Testing Mock Camera (Fallback) ===" << std::endl;

    auto camera_service = std::make_unique<CameraService>();

    std::cout << "\n[TEST] Initializing with mock camera..." << std::endl;
    bool init_success = camera_service->Initialize("mock");
    if (!init_success) {
        std::cerr << "❌ Failed to initialize mock camera" << std::endl;
        return;
    }
    std::cout << "✅ Mock camera initialized" << std::endl;

    auto cameras = camera_service->GetCameras();
    std::cout << "✅ Found " << cameras.size() << " mock camera(s)" << std::endl;

    if (!cameras.empty()) {
        std::string camera_id = cameras[0].at("id");
        camera_service->ConfigureCamera(camera_id, 640, 480, 30, "RAW_RGB");
        camera_service->StartStreaming(camera_id, "medium");

        std::this_thread::sleep_for(std::chrono::milliseconds(200));

        auto frame = camera_service->GetNextFrame();
        if (frame) {
            std::cout << "✅ Mock frame captured: " << frame->width << "x" << frame->height << std::endl;
        }

        camera_service->StopStreaming();
    }

    std::cout << "✅ Mock camera test complete" << std::endl;
}

int main() {
    std::cout << "╔════════════════════════════════════════════════════════╗" << std::endl;
    std::cout << "║   dreamKIT Camera Service - Real Device Test          ║" << std::endl;
    std::cout << "║   Testing V4L2 Camera Integration                     ║" << std::endl;
    std::cout << "╚════════════════════════════════════════════════════════╝" << std::endl;

    std::cout << "\nDevice Information:" << std::endl;
    std::cout << "  Camera devices: /dev/video0, /dev/video1" << std::endl;
    std::cout << "  Platform: NVIDIA Jetson (ARM64)" << std::endl;

    // Test V4L2 camera
    test_v4l2_camera();

    // Test mock camera as fallback
    std::cout << "\n" << std::string(60, '=') << std::endl;
    test_mock_camera();

    std::cout << "\n╔════════════════════════════════════════════════════════╗" << std::endl;
    std::cout << "║   All Camera Tests Complete                           ║" << std::endl;
    std::cout << "╚════════════════════════════════════════════════════════╝" << std::endl;

    return 0;
}
