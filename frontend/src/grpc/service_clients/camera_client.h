#pragma once

#include <QObject>
#include <QImage>
#include <QString>
#include <QVariant>
#include <QVariantList>
#include <QThread>
#include <memory>
#include <atomic>
#include <grpcpp/grpcpp.h>
#include "services.grpc.pb.h"

namespace dreamkit {
namespace grpc {

/**
 * @brief Client for camera service gRPC communication
 * Handles streaming video frames from backend camera service
 */
class CameraClient : public QObject {
    Q_OBJECT

public:
    explicit CameraClient(const std::string& server_address, QObject* parent = nullptr);
    ~CameraClient();

    // Get available cameras
    Q_INVOKABLE QVariantList getCameras();

    // Configure camera
    Q_INVOKABLE bool configureCamera(const QString& cameraId, int width, int height, int fps, const QString& format);

    // Start streaming from a specific camera
    Q_INVOKABLE bool startStreaming(const QString& cameraId, const QString& quality = "medium");

    // Stop streaming
    Q_INVOKABLE void stopStreaming();

    // Check if currently streaming
    Q_INVOKABLE bool isStreaming() const { return streaming_.load(); }

signals:
    void frameReceived(const QImage& frame);
    void cameraError(const QString& error);
    void streamingStarted();
    void streamingStopped();
    void cameraListUpdated(const QVariantList& cameras);

private:
    void streamingThread();
    QImage convertFrameToImage(const automotive::api::VideoFrame& frame);

    std::shared_ptr<::grpc::Channel> channel_;
    std::unique_ptr<automotive::api::CameraService::Stub> stub_;

    std::atomic<bool> streaming_;
    std::atomic<bool> stop_requested_;
    std::unique_ptr<std::thread> stream_thread_;

    std::string current_camera_id_;
    std::string current_quality_;

    ::grpc::ClientContext stream_context_;
};

} // namespace grpc
} // namespace dreamkit
