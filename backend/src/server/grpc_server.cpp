/**
 * @file grpc_server.cpp
 * @brief Implementation of gRPC server (stub for demo)
 */

#include "grpc_server.h"
#include "../utils/logger.h"

namespace dreamkit {
namespace server {

GrpcServer::GrpcServer() = default;
GrpcServer::~GrpcServer() = default;

bool GrpcServer::Initialize(const std::string& address, int port, bool enable_tls) {
    LOG_INFO("GrpcServer initialized (demo mode)");
    is_running_ = true;
    return true;
}

void GrpcServer::Run() {
    LOG_INFO("GrpcServer running...");
}

void GrpcServer::Shutdown() {
    LOG_INFO("GrpcServer shutdown");
    is_running_ = false;
}

} // namespace server
} // namespace dreamkit
