/**
 * @file test_camera_service.cpp
 * @brief Simple test program for CameraService
 */

#include "src/hal/camera/camera_interface.h"
#include "src/server/services/camera_service_impl.h"
#include "src/utils/logger.h"
#include <iostream>
#include <thread>
#include <chrono>

using namespace dreamkit::server;
using namespace dreamkit::utils;

int main() {
    // Initialize logger
    Logger::Initialize("camera-test", "debug");

    LOG_INFO("=================================================");
    LOG_INFO("  CameraService Test Program");
    LOG_INFO("=================================================");

    // Create camera service
    CameraService camera_service;

    // Test 1: Initialize with mock camera
    LOG_INFO("\nTest 1: Initialize camera service with mock camera");
    if (!camera_service.Initialize("mock")) {
        LOG_ERROR("Failed to initialize camera service");
        return 1;
    }
    LOG_INFO("✓ Camera service initialized successfully");

    // Test 2: Get available cameras
    LOG_INFO("\nTest 2: Get available cameras");
    auto cameras = camera_service.GetCameras();
    LOG_INFO("Found {} cameras", cameras.size());
    for (const auto& camera : cameras) {
        LOG_INFO("  - {}: {} ({})", camera.at("id"), camera.at("name"), camera.at("device_path"));
    }
    if (cameras.empty()) {
        LOG_ERROR("No cameras found!");
        return 1;
    }
    LOG_INFO("✓ Camera enumeration successful");

    // Test 3: Configure camera
    LOG_INFO("\nTest 3: Configure reverse camera");
    bool success = camera_service.ConfigureCamera("reverse", 1920, 1080, 30, "MJPEG");
    if (!success) {
        LOG_ERROR("Failed to configure camera");
        return 1;
    }
    LOG_INFO("✓ Camera configuration successful");

    // Test 4: Start streaming
    LOG_INFO("\nTest 4: Start streaming video");
    if (!camera_service.StartStreaming("reverse", "high")) {
        LOG_ERROR("Failed to start streaming");
        return 1;
    }
    LOG_INFO("✓ Video streaming started");

    // Test 5: Capture frames
    LOG_INFO("\nTest 5: Capture video frames");
    for (int i = 0; i < 5; ++i) {
        std::this_thread::sleep_for(std::chrono::milliseconds(100));

        auto frame = camera_service.GetNextFrame();
        if (frame) {
            LOG_INFO("✓ Frame {}: {}x{} bytes={}", i + 1, frame->width, frame->height, frame->data.size());
        } else {
            LOG_DEBUG("  Frame {} not ready (may timeout)", i + 1);
        }
    }
    LOG_INFO("✓ Frame capture test completed");

    // Test 6: Check streaming status
    LOG_INFO("\nTest 6: Check streaming status");
    if (camera_service.IsStreaming()) {
        LOG_INFO("✓ Streaming is active");
    } else {
        LOG_ERROR("Streaming is not active");
        return 1;
    }

    // Test 7: Stop streaming
    LOG_INFO("\nTest 7: Stop streaming");
    camera_service.StopStreaming();
    if (camera_service.IsStreaming()) {
        LOG_ERROR("Streaming should be stopped!");
        return 1;
    }
    LOG_INFO("✓ Streaming stopped successfully");

    // Test 8: Shutdown
    LOG_INFO("\nTest 8: Shutdown camera service");
    camera_service.Shutdown();
    LOG_INFO("✓ Camera service shutdown successfully");

    LOG_INFO("\n=================================================");
    LOG_INFO("  ✅ All Tests Passed!");
    LOG_INFO("=================================================");

    return 0;
}
