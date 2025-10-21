/**
 * @file grpc_server.h
 * @brief Main gRPC server implementation (stub)
 */

#pragma once
#include <memory>
#include <string>
#include <atomic>

namespace dreamkit {
namespace server {

class GrpcServer {
public:
    GrpcServer();
    ~GrpcServer();

    bool Initialize(const std::string& address, int port, bool enable_tls = false);
    void Run();
    void Shutdown();
    bool IsRunning() const { return is_running_; }

private:
    std::atomic<bool> is_running_{false};
};

} // namespace server
} // namespace dreamkit
