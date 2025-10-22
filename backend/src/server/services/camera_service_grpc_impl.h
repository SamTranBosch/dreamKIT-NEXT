/**
 * @file camera_service_grpc_impl.h
 * @brief gRPC Async Service implementation for Camera Service
 * @version 1.0.0
 * @date 2025-10-21
 */

#pragma once

#include <grpcpp/grpcpp.h>
#include "services.grpc.pb.h"
#include "camera_service_impl.h"
#include <memory>
#include <thread>

namespace dreamkit {
namespace server {

/**
 * @class CameraServiceGrpcImpl
 * @brief Async gRPC service implementation for camera operations
 *
 * Wraps the CameraService implementation with gRPC async server handling
 */
class CameraServiceGrpcImpl final : public automotive::api::CameraService::AsyncService {
public:
    CameraServiceGrpcImpl();
    ~CameraServiceGrpcImpl();

    /**
     * Initialize the service
     */
    bool Initialize(const std::string& hal_mode = "mock");

    /**
     * Shutdown the service
     */
    void Shutdown();

    /**
     * Process async RPC requests
     * This should be called in a dedicated thread
     */
    void ProcessRequests(grpc::ServerCompletionQueue* cq);

private:
    std::unique_ptr<CameraService> camera_service_;
    bool is_running_;

    // RPC Handler classes for async operations
    class HandlerBase;
    class GetCamerasHandler;
    class ConfigureCameraHandler;
    class StreamCameraHandler;
};

} // namespace server
} // namespace dreamkit
