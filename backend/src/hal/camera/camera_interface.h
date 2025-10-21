/**
 * @file camera_interface.h
 * @brief Abstract interface for camera HAL implementations
 */

#pragma once

#include <vector>
#include <string>
#include <map>
#include <memory>

namespace dreamkit {
namespace hal {

// Forward declaration for VideoFrame
struct VideoFrameData {
    std::vector<uint8_t> data;
    int width = 0;
    int height = 0;
    std::string format;  // "MJPEG", "H264", "RAW_RGB"
    int64_t timestamp_us = 0;
};

/**
 * @class CameraHAL
 * @brief Abstract base class for camera hardware abstraction
 */
class CameraHAL {
public:
    virtual ~CameraHAL() = default;

    /**
     * Initialize the camera HAL
     * @return true if initialization successful
     */
    virtual bool Initialize() = 0;

    /**
     * Shutdown the camera HAL
     */
    virtual void Shutdown() = 0;

    /**
     * Get list of available cameras
     * @return Vector of maps with camera info (id, name, device_path)
     */
    virtual std::vector<std::map<std::string, std::string>> GetAvailableCameras() = 0;

    /**
     * Configure camera parameters
     * @param camera_id Camera identifier
     * @param width Resolution width
     * @param height Resolution height
     * @param fps Target frames per second
     * @param format Output format (MJPEG, H264, RAW_RGB)
     * @return true if configuration successful
     */
    virtual bool ConfigureCamera(const std::string& camera_id, int width, int height, int fps, const std::string& format) = 0;

    /**
     * Capture a frame from the camera
     * @param camera_id Camera identifier
     * @param quality Quality level (low, medium, high)
     * @return Shared pointer to frame data, or nullptr if failed
     */
    virtual std::shared_ptr<VideoFrameData> CaptureFrame(const std::string& camera_id, const std::string& quality) = 0;
};

} // namespace hal
} // namespace dreamkit
