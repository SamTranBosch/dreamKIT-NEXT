/**
 * @file grpc_server.h
 * @brief Main gRPC server implementation
 */

#pragma once
#include <memory>
#include <string>
#include <atomic>
#include <vector>
#include <thread>
#include <grpcpp/grpcpp.h>

namespace dreamkit {
namespace server {

// Forward declarations
class CameraServiceGrpcImpl;

class GrpcServer {
public:
    GrpcServer();
    ~GrpcServer();

    bool Initialize(const std::string& address, int port, bool enable_tls = false);
    void Run();
    void Shutdown();
    void Wait();
    bool IsRunning() const { return is_running_; }

private:
    std::atomic<bool> is_running_{false};
    std::unique_ptr<grpc::Server> server_;
    std::unique_ptr<grpc::ServerCompletionQueue> cq_;
    std::unique_ptr<CameraServiceGrpcImpl> camera_service_;
    std::vector<std::unique_ptr<std::thread>> worker_threads_;
    std::string server_address_;
};

} // namespace server
} // namespace dreamkit
