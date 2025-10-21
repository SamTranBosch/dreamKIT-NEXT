/**
 * @file v4l2_camera.h
 * @brief V4L2 (Video for Linux 2) camera HAL implementation
 */

#pragma once

#include "camera_interface.h"
#include <map>
#include <string>
#include <atomic>

namespace dreamkit {
namespace hal {

/**
 * @class V4L2Camera
 * @brief Camera implementation using V4L2 API (real hardware)
 * Works on Linux with USB cameras or CSI cameras on Jetson
 */
class V4L2Camera : public CameraHAL {
public:
    V4L2Camera();
    ~V4L2Camera() override;

    bool Initialize() override;
    void Shutdown() override;
    std::vector<std::map<std::string, std::string>> GetAvailableCameras() override;
    bool ConfigureCamera(const std::string& camera_id, int width, int height, int fps, const std::string& format) override;
    std::shared_ptr<VideoFrameData> CaptureFrame(const std::string& camera_id, const std::string& quality) override;

private:
    struct CameraDevice {
        std::string id;
        std::string name;
        std::string device_path;
        int fd;  // File descriptor
        int width;
        int height;
        int fps;
        std::string format;
    };

    std::map<std::string, CameraDevice> cameras_;
    std::atomic<bool> initialized_{false};

    /**
     * Enumerate V4L2 devices in /dev/video*
     */
    void EnumerateCameras();

    /**
     * Generate a test pattern frame (for when no hardware available)
     */
    std::shared_ptr<VideoFrameData> GenerateTestFrame(const std::string& camera_id, const std::string& quality);

    /**
     * Convert quality string to resolution
     */
    void QualityToResolution(const std::string& quality, int& width, int& height);
};

} // namespace hal
} // namespace dreamkit
