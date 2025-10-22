/**
 * @file camera_service_grpc_impl.cpp
 * @brief Implementation of gRPC Async Camera Service
 */

#include "camera_service_grpc_impl.h"
#include "../../utils/logger.h"
#include "../../hal/camera/camera_interface.h"

namespace dreamkit {
namespace server {

// ============================================================================
// Base Handler Interface
// ============================================================================
class CameraServiceGrpcImpl::HandlerBase {
public:
    virtual ~HandlerBase() = default;
    virtual void Proceed() = 0;
};

// ============================================================================
// GetCameras RPC Handler
// ============================================================================
class CameraServiceGrpcImpl::GetCamerasHandler : public CameraServiceGrpcImpl::HandlerBase {
public:
    GetCamerasHandler(automotive::api::CameraService::AsyncService* service,
                      grpc::ServerCompletionQueue* cq,
                      CameraService* camera_service)
        : service_(service), cq_(cq), camera_service_(camera_service), responder_(&ctx_) {
        Proceed();
    }

    void Proceed() {
        if (status_ == CallStatus::CREATE) {
            status_ = CallStatus::PROCESS;
            service_->RequestGetCameras(&ctx_, &request_, &responder_, cq_, cq_, this);
        } else if (status_ == CallStatus::PROCESS) {
            // Spawn new instance to serve new clients
            new GetCamerasHandler(service_, cq_, camera_service_);

            // Process the request
            auto cameras = camera_service_->GetCameras();
            for (const auto& cam : cameras) {
                auto* camera_info = response_.add_cameras();
                camera_info->set_id(cam.at("id"));
                camera_info->set_name(cam.at("name"));
                camera_info->set_device_path(cam.at("device_path"));
                camera_info->set_is_active(false);
                camera_info->add_supported_formats("MJPEG");
                camera_info->add_supported_formats("RAW_RGB");
            }

            status_ = CallStatus::FINISH;
            responder_.Finish(response_, grpc::Status::OK, this);
        } else {
            GPR_ASSERT(status_ == CallStatus::FINISH);
            delete this;
        }
    }

private:
    enum class CallStatus { CREATE, PROCESS, FINISH };
    automotive::api::CameraService::AsyncService* service_;
    grpc::ServerCompletionQueue* cq_;
    CameraService* camera_service_;
    grpc::ServerContext ctx_;
    automotive::api::Empty request_;
    automotive::api::CameraList response_;
    grpc::ServerAsyncResponseWriter<automotive::api::CameraList> responder_;
    CallStatus status_{CallStatus::CREATE};
};

// ============================================================================
// ConfigureCamera RPC Handler
// ============================================================================
class CameraServiceGrpcImpl::ConfigureCameraHandler : public CameraServiceGrpcImpl::HandlerBase {
public:
    ConfigureCameraHandler(automotive::api::CameraService::AsyncService* service,
                           grpc::ServerCompletionQueue* cq,
                           CameraService* camera_service)
        : service_(service), cq_(cq), camera_service_(camera_service), responder_(&ctx_) {
        Proceed();
    }

    void Proceed() {
        if (status_ == CallStatus::CREATE) {
            status_ = CallStatus::PROCESS;
            service_->RequestConfigureCamera(&ctx_, &request_, &responder_, cq_, cq_, this);
        } else if (status_ == CallStatus::PROCESS) {
            new ConfigureCameraHandler(service_, cq_, camera_service_);

            LOG_INFO("ConfigureCamera RPC received: camera_id={}, {}x{}@{}fps, format={}",
                     request_.camera_id(), request_.width(), request_.height(),
                     request_.fps(), request_.format());

            bool success = camera_service_->ConfigureCamera(
                request_.camera_id(),
                request_.width(),
                request_.height(),
                request_.fps(),
                request_.format()
            );

            LOG_INFO("ConfigureCamera result: {}", success ? "success" : "failed");

            response_.set_success(success);
            response_.set_message(success ? "Camera configured successfully" : "Failed to configure camera");

            status_ = CallStatus::FINISH;
            responder_.Finish(response_, grpc::Status::OK, this);
        } else {
            GPR_ASSERT(status_ == CallStatus::FINISH);
            delete this;
        }
    }

private:
    enum class CallStatus { CREATE, PROCESS, FINISH };
    automotive::api::CameraService::AsyncService* service_;
    grpc::ServerCompletionQueue* cq_;
    CameraService* camera_service_;
    grpc::ServerContext ctx_;
    automotive::api::CameraConfig request_;
    automotive::api::CameraStatus response_;
    grpc::ServerAsyncResponseWriter<automotive::api::CameraStatus> responder_;
    CallStatus status_{CallStatus::CREATE};
};

// ============================================================================
// StreamCamera RPC Handler
// ============================================================================
class CameraServiceGrpcImpl::StreamCameraHandler : public CameraServiceGrpcImpl::HandlerBase {
public:
    StreamCameraHandler(automotive::api::CameraService::AsyncService* service,
                        grpc::ServerCompletionQueue* cq,
                        CameraService* camera_service)
        : service_(service), cq_(cq), camera_service_(camera_service), responder_(&ctx_),
          status_(CallStatus::CREATE), write_pending_(false) {
        Proceed();
    }

    void Proceed() {
        if (status_ == CallStatus::CREATE) {
            status_ = CallStatus::PROCESS;
            service_->RequestStreamReverseCamera(&ctx_, &request_, &responder_, cq_, cq_, this);
        } else if (status_ == CallStatus::PROCESS) {
            new StreamCameraHandler(service_, cq_, camera_service_);

            // Start streaming
            bool started = camera_service_->StartStreaming(request_.camera_id(), request_.quality());

            if (started) {
                LOG_INFO("Started streaming camera: {}", request_.camera_id());

                // Stream frames continuously until client disconnects or error occurs
                int frame_count = 0;
                while (camera_service_->IsStreaming() && !ctx_.IsCancelled()) {
                    auto frame_data = camera_service_->GetNextFrame();
                    if (!frame_data) {
                        LOG_WARN("No frame data available, stopping stream");
                        break;
                    }

                    automotive::api::VideoFrame frame;
                    frame.set_data(frame_data->data.data(), frame_data->data.size());
                    frame.set_width(frame_data->width);
                    frame.set_height(frame_data->height);
                    frame.set_format(frame_data->format);
                    frame.set_timestamp_us(frame_data->timestamp_us);
                    frame.set_sequence(frame_count++);

                    // Use async Write with tag - simplified blocking approach
                    // For a real async impl, this would need state machine and completion queue handling
                    responder_.Write(frame, this);

                    // Small delay to control frame rate (will be limited by camera FPS)
                    std::this_thread::sleep_for(std::chrono::milliseconds(10));

                    if (frame_count % 100 == 0) {
                        LOG_DEBUG("Streamed {} frames", frame_count);
                    }
                }

                camera_service_->StopStreaming();
                LOG_INFO("Stream ended, total frames: {}", frame_count);
            } else {
                LOG_ERROR("Failed to start streaming");
            }

            status_ = CallStatus::FINISH;
            responder_.Finish(grpc::Status::OK, this);
        } else {
            GPR_ASSERT(status_ == CallStatus::FINISH);
            delete this;
        }
    }

private:
    enum class CallStatus { CREATE, PROCESS, FINISH };
    automotive::api::CameraService::AsyncService* service_;
    grpc::ServerCompletionQueue* cq_;
    CameraService* camera_service_;
    grpc::ServerContext ctx_;
    automotive::api::CameraStreamRequest request_;
    grpc::ServerAsyncWriter<automotive::api::VideoFrame> responder_;
    CallStatus status_;
    bool write_pending_;
};

// ============================================================================
// CameraServiceGrpcImpl Implementation
// ============================================================================

CameraServiceGrpcImpl::CameraServiceGrpcImpl()
    : camera_service_(std::make_unique<CameraService>())
    , is_running_(false) {
}

CameraServiceGrpcImpl::~CameraServiceGrpcImpl() {
    Shutdown();
}

bool CameraServiceGrpcImpl::Initialize(const std::string& hal_mode) {
    LOG_INFO("Initializing CameraServiceGrpcImpl with HAL mode: {}", hal_mode);

    if (!camera_service_->Initialize(hal_mode)) {
        LOG_ERROR("Failed to initialize camera service");
        return false;
    }

    is_running_ = true;
    LOG_INFO("CameraServiceGrpcImpl initialized successfully");
    return true;
}

void CameraServiceGrpcImpl::Shutdown() {
    if (is_running_) {
        LOG_INFO("Shutting down CameraServiceGrpcImpl");
        is_running_ = false;
        camera_service_->Shutdown();
    }
}

void CameraServiceGrpcImpl::ProcessRequests(grpc::ServerCompletionQueue* cq) {
    // Spawn initial handlers
    new GetCamerasHandler(this, cq, camera_service_.get());
    new ConfigureCameraHandler(this, cq, camera_service_.get());
    new StreamCameraHandler(this, cq, camera_service_.get());

    void* tag;
    bool ok;

    while (cq->Next(&tag, &ok)) {
        if (ok) {
            // The tag is a pointer to a HandlerBase-derived object
            // Call Proceed() through the base class interface
            auto* handler = static_cast<HandlerBase*>(tag);
            handler->Proceed();
        }
    }
}

} // namespace server
} // namespace dreamkit
