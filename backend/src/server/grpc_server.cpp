/**
 * @file grpc_server.cpp
 * @brief Implementation of gRPC server
 */

#include "grpc_server.h"
#include "services/camera_service_grpc_impl.h"
#include "../utils/logger.h"
#include <cstdlib>

namespace dreamkit {
namespace server {

GrpcServer::GrpcServer() = default;

GrpcServer::~GrpcServer() {
    Shutdown();
}

bool GrpcServer::Initialize(const std::string& address, int port, bool enable_tls) {
    server_address_ = address + ":" + std::to_string(port);

    LOG_INFO("Initializing gRPC server on {}", server_address_);

    // Create camera service
    camera_service_ = std::make_unique<CameraServiceGrpcImpl>();

    // Check for camera mode environment variable, default to v4l2
    const char* camera_mode_env = std::getenv("CAMERA_MODE");
    std::string camera_mode = camera_mode_env ? camera_mode_env : "v4l2";

    LOG_INFO("Camera mode: {}", camera_mode);

    if (!camera_service_->Initialize(camera_mode)) {
        LOG_ERROR("Failed to initialize camera service");
        return false;
    }

    // Build server
    grpc::ServerBuilder builder;

    // Listen on the given address without authentication
    builder.AddListeningPort(server_address_, grpc::InsecureServerCredentials());

    // Register async services
    builder.RegisterService(camera_service_.get());

    // Get completion queue
    cq_ = builder.AddCompletionQueue();

    // Assemble the server
    server_ = builder.BuildAndStart();

    if (!server_) {
        LOG_ERROR("Failed to start gRPC server");
        return false;
    }

    is_running_ = true;
    LOG_INFO("gRPC server started successfully on {}", server_address_);
    return true;
}

void GrpcServer::Run() {
    if (!is_running_) {
        LOG_ERROR("Server not initialized");
        return;
    }

    LOG_INFO("Starting gRPC server worker threads");

    // Start worker thread for handling async requests
    worker_threads_.push_back(std::make_unique<std::thread>([this]() {
        LOG_INFO("Worker thread started");
        camera_service_->ProcessRequests(cq_.get());
        LOG_INFO("Worker thread ended");
    }));

    LOG_INFO("gRPC server is now handling requests on {}", server_address_);
}

void GrpcServer::Wait() {
    if (server_) {
        server_->Wait();
    }
}

void GrpcServer::Shutdown() {
    if (!is_running_) {
        return;
    }

    LOG_INFO("Shutting down gRPC server");
    is_running_ = false;

    // Shutdown services
    if (camera_service_) {
        camera_service_->Shutdown();
    }

    // Shutdown server
    if (server_) {
        server_->Shutdown();
    }

    // Shutdown completion queue
    if (cq_) {
        cq_->Shutdown();
    }

    // Join worker threads
    for (auto& thread : worker_threads_) {
        if (thread && thread->joinable()) {
            thread->join();
        }
    }
    worker_threads_.clear();

    LOG_INFO("gRPC server shutdown complete");
}

} // namespace server
} // namespace dreamkit
