#include "camera_client.h"
#include <QDebug>
#include <QBuffer>
#include <QImageReader>
#include <QVariantMap>

namespace dreamkit {
namespace grpc {

CameraClient::CameraClient(const std::string& server_address, QObject* parent)
    : QObject(parent)
    , streaming_(false)
    , stop_requested_(false)
{
    qDebug() << "Initializing CameraClient for" << QString::fromStdString(server_address);

    // Create gRPC channel
    channel_ = ::grpc::CreateChannel(server_address, ::grpc::InsecureChannelCredentials());
    stub_ = automotive::api::CameraService::NewStub(channel_);

    if (!channel_) {
        qWarning() << "Failed to create gRPC channel";
        emit cameraError("Failed to connect to backend");
    } else {
        qDebug() << "CameraClient initialized successfully";
    }
}

CameraClient::~CameraClient() {
    qDebug() << "Destroying CameraClient";
    stopStreaming();
}

QVariantList CameraClient::getCameras() {
    qDebug() << "Getting available cameras...";

    automotive::api::Empty request;
    automotive::api::CameraList response;
    ::grpc::ClientContext context;

    ::grpc::Status status = stub_->GetCameras(&context, request, &response);

    QVariantList result;

    if (status.ok()) {
        qDebug() << "Found" << response.cameras_size() << "cameras";

        for (int i = 0; i < response.cameras_size(); ++i) {
            const auto& cam = response.cameras(i);
            QVariantMap camMap;
            camMap["id"] = QString::fromStdString(cam.id());
            camMap["name"] = QString::fromStdString(cam.name());
            camMap["device_path"] = QString::fromStdString(cam.device_path());
            camMap["is_active"] = cam.is_active();

            QStringList formats;
            for (int j = 0; j < cam.supported_formats_size(); ++j) {
                formats << QString::fromStdString(cam.supported_formats(j));
            }
            camMap["supported_formats"] = formats;

            result.append(camMap);

            qDebug() << "  -" << camMap["id"].toString() << ":" << camMap["name"].toString();
        }

        emit cameraListUpdated(result);
    } else {
        qWarning() << "GetCameras failed:" << QString::fromStdString(status.error_message());
        emit cameraError("Failed to get camera list: " + QString::fromStdString(status.error_message()));
    }

    return result;
}

bool CameraClient::configureCamera(const QString& cameraId, int width, int height, int fps, const QString& format) {
    qDebug() << "Configuring camera:" << cameraId << width << "x" << height << "@" << fps << "fps" << format;

    automotive::api::CameraConfig request;
    request.set_camera_id(cameraId.toStdString());
    request.set_width(width);
    request.set_height(height);
    request.set_fps(fps);
    request.set_format(format.toStdString());

    automotive::api::CameraStatus response;
    ::grpc::ClientContext context;

    ::grpc::Status status = stub_->ConfigureCamera(&context, request, &response);

    if (status.ok() && response.success()) {
        qDebug() << "Camera configured successfully";
        return true;
    } else {
        QString errorMsg = status.ok()
            ? QString::fromStdString(response.message())
            : QString::fromStdString(status.error_message());
        qWarning() << "ConfigureCamera failed:" << errorMsg;
        emit cameraError("Failed to configure camera: " + errorMsg);
        return false;
    }
}

bool CameraClient::startStreaming(const QString& cameraId, const QString& quality) {
    qDebug() << "Starting stream for camera:" << cameraId << "quality:" << quality;

    if (streaming_.load()) {
        qWarning() << "Already streaming, stopping previous stream first";
        stopStreaming();
    }

    current_camera_id_ = cameraId.toStdString();
    current_quality_ = quality.toStdString();
    stop_requested_.store(false);
    streaming_.store(true);

    // Start streaming thread
    stream_thread_ = std::make_unique<std::thread>(&CameraClient::streamingThread, this);

    emit streamingStarted();
    return true;
}

void CameraClient::stopStreaming() {
    qDebug() << "Stopping camera stream...";

    if (!streaming_.load()) {
        return;
    }

    stop_requested_.store(true);

    // Cancel the streaming context
    stream_context_.TryCancel();

    // Wait for streaming thread to finish
    if (stream_thread_ && stream_thread_->joinable()) {
        stream_thread_->join();
    }

    streaming_.store(false);
    emit streamingStopped();

    qDebug() << "Camera stream stopped";
}

void CameraClient::streamingThread() {
    qDebug() << "Streaming thread started for camera:" << QString::fromStdString(current_camera_id_);

    automotive::api::CameraStreamRequest request;
    request.set_camera_id(current_camera_id_);
    request.set_quality(current_quality_);

    automotive::api::VideoFrame frame;

    // Create a new context for this stream
    ::grpc::ClientContext context;

    auto reader = stub_->StreamReverseCamera(&context, request);

    int frame_count = 0;
    while (!stop_requested_.load() && reader->Read(&frame)) {
        frame_count++;

        // Convert frame to QImage and emit signal
        QImage image = convertFrameToImage(frame);
        if (!image.isNull()) {
            emit frameReceived(image);

            if (frame_count % 30 == 0) {  // Log every 30 frames
                qDebug() << "Received frame" << frame_count
                         << "- Size:" << frame.data().size() << "bytes"
                         << "Resolution:" << frame.width() << "x" << frame.height()
                         << "Format:" << QString::fromStdString(frame.format());
            }
        } else {
            qWarning() << "Failed to convert frame" << frame_count;
        }
    }

    ::grpc::Status status = reader->Finish();

    if (!status.ok() && !stop_requested_.load()) {
        qWarning() << "Streaming ended with error:" << QString::fromStdString(status.error_message());
        emit cameraError("Stream error: " + QString::fromStdString(status.error_message()));
    }

    qDebug() << "Streaming thread ended. Total frames:" << frame_count;
}

QImage CameraClient::convertFrameToImage(const automotive::api::VideoFrame& frame) {
    const std::string& format = frame.format();
    QImage image;

    if (format == "MJPEG") {
        // Decode MJPEG frame
        QByteArray frameData(frame.data().data(), frame.data().size());
        QBuffer buffer(&frameData);
        buffer.open(QIODevice::ReadOnly);

        QImageReader reader(&buffer, "JPEG");
        image = reader.read();

        if (image.isNull()) {
            qWarning() << "Failed to decode MJPEG frame:" << reader.errorString();
        }

    } else if (format == "RAW_RGB") {
        // Create QImage from raw RGB data
        int width = frame.width();
        int height = frame.height();
        const auto& data = frame.data();

        if (data.size() == width * height * 3) {
            image = QImage(width, height, QImage::Format_RGB888);
            memcpy(image.bits(), data.data(), data.size());
        } else {
            qWarning() << "Invalid RAW_RGB frame size:" << data.size() << "expected:" << (width * height * 3);
        }

    } else if (format == "H264") {
        qWarning() << "H264 decoding not implemented yet";
        // TODO: Implement H264 decoding using ffmpeg or hardware decoder

    } else {
        qWarning() << "Unsupported frame format:" << QString::fromStdString(format);
    }

    return image;
}

} // namespace grpc
} // namespace dreamkit
