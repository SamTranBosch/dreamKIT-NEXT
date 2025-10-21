/**
 * @file mock_camera.h
 * @brief Mock camera implementation for testing without hardware
 */

#pragma once

#include "camera_interface.h"
#include <atomic>

namespace dreamkit {
namespace hal {

/**
 * @class MockCamera
 * @brief Camera implementation that generates synthetic test frames
 * Used for testing and development without real hardware
 */
class MockCamera : public CameraHAL {
public:
    MockCamera();
    ~MockCamera() override;

    bool Initialize() override;
    void Shutdown() override;
    std::vector<std::map<std::string, std::string>> GetAvailableCameras() override;
    bool ConfigureCamera(const std::string& camera_id, int width, int height, int fps, const std::string& format) override;
    std::shared_ptr<VideoFrameData> CaptureFrame(const std::string& camera_id, const std::string& quality) override;

private:
    std::atomic<int> frame_count_{0};
    std::atomic<bool> initialized_{false};

    /**
     * Generate a test pattern frame
     */
    std::shared_ptr<VideoFrameData> GenerateTestPattern(int width, int height, const std::string& pattern_type);

    /**
     * Create a checkerboard pattern
     */
    std::shared_ptr<VideoFrameData> CreateCheckerboardFrame(int width, int height);

    /**
     * Create a gradient pattern
     */
    std::shared_ptr<VideoFrameData> CreateGradientFrame(int width, int height);

    /**
     * Create a moving pattern
     */
    std::shared_ptr<VideoFrameData> CreateMovingPatternFrame(int width, int height);
};

} // namespace hal
} // namespace dreamkit
