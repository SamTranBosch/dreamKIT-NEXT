/**
 * @file camera_service_impl.h
 * @brief Camera Service gRPC implementation
 * @details Handles reverse camera streaming and camera configuration
 */

#pragma once

#include <memory>
#include <string>
#include <vector>
#include <queue>
#include <mutex>
#include <condition_variable>
#include <thread>
#include <atomic>
#include <map>

// Forward declare HAL classes
namespace dreamkit { namespace hal {
class CameraHAL;
struct VideoFrameData;
} }

namespace dreamkit {
namespace server {

/**
 * @class CameraService
 * @brief Implements the gRPC Camera Service
 *
 * Provides:
 * - Camera enumeration (GetCameras)
 * - Camera configuration (ConfigureCamera)
 * - Video streaming (StreamReverseCamera)
 */
class CameraService {
public:
    CameraService();
    ~CameraService();

    /**
     * Initialize the camera service
     * @param hal_mode "mock" for testing, "v4l2" for real hardware
     * @return true if initialization successful
     */
    bool Initialize(const std::string& hal_mode = "mock");

    /**
     * Shutdown the camera service
     */
    void Shutdown();

    // gRPC RPC Methods (called by the async service)

    /**
     * Get list of available cameras
     * @return Vector of camera info maps
     */
    std::vector<std::map<std::string, std::string>> GetCameras();

    /**
     * Configure camera parameters
     * @param camera_id Camera ID
     * @param width Resolution width
     * @param height Resolution height
     * @param fps Target FPS
     * @param format Output format
     * @return true if successful
     */
    bool ConfigureCamera(const std::string& camera_id, int width, int height, int fps, const std::string& format);

    /**
     * Start streaming video from a camera
     * @param camera_id Camera identifier
     * @param quality Quality level (low, medium, high)
     * @return true if streaming started successfully
     */
    bool StartStreaming(const std::string& camera_id, const std::string& quality);

    /**
     * Stop video streaming
     */
    void StopStreaming();

    /**
     * Get next video frame (for streaming)
     * @return Frame data or nullptr if no frame available
     */
    std::shared_ptr<hal::VideoFrameData> GetNextFrame();

    /**
     * Check if streaming is active
     */
    bool IsStreaming() const { return is_streaming_; }

private:
    std::unique_ptr<hal::CameraHAL> camera_hal_;
    std::atomic<bool> is_initialized_{false};
    std::atomic<bool> is_streaming_{false};

    std::string current_camera_id_;
    std::string current_quality_;

    // Frame queue for streaming
    std::queue<std::shared_ptr<hal::VideoFrameData>> frame_queue_;
    std::mutex frame_queue_mutex_;
    std::condition_variable frame_queue_cv_;
    static constexpr size_t MAX_QUEUE_SIZE = 10;

    // Streaming thread
    std::thread streaming_thread_;
    std::atomic<bool> streaming_stop_requested_{false};

    void StreamingThreadFunc();
};

} // namespace server
} // namespace dreamkit
