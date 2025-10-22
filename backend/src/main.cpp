/**
 * @file main.cpp
 * @brief Main entry point for dreamKIT Backend Server
 * @version 1.0.0
 * @date 2025-10-21
 */

#include "utils/logger.h"
#include "utils/config_manager.h"
#include "server/grpc_server.h"
#include <csignal>
#include <iostream>
#include <memory>

namespace {
    volatile std::sig_atomic_t g_signal_status = 0;
    std::unique_ptr<dreamkit::server::GrpcServer> g_server;
}

void signal_handler(int signal) {
    g_signal_status = signal;
    std::cout << "Received signal " << signal << ", shutting down..." << std::endl;
    if (g_server) {
        g_server->Shutdown();
    }
}

int main(int argc, char** argv) {
    try {
        // Initialize logger
        dreamkit::utils::Logger::Initialize("dreamkit-backend", "info");

        LOG_INFO("=================================================");
        LOG_INFO("   dreamKIT Backend Server v1.0.0");
        LOG_INFO("   NVIDIA Jetson Orin Optimized with gRPC");
        LOG_INFO("=================================================");

        // Load configuration
        std::string config_path = (argc > 1) ? argv[1] : "/etc/dreamkit/server_config.yaml";
        LOG_INFO("Configuration path: {}", config_path);

        auto& config = dreamkit::utils::ConfigManager::GetInstance();
        if (!config.LoadFromFile(config_path)) {
            LOG_WARN("Failed to load configuration, using defaults");
        }

        // Setup signal handlers
        std::signal(SIGINT, signal_handler);
        std::signal(SIGTERM, signal_handler);

        // Create and initialize gRPC server
        g_server = std::make_unique<dreamkit::server::GrpcServer>();

        if (!g_server->Initialize("0.0.0.0", 50051, false)) {
            LOG_ERROR("Failed to initialize gRPC server");
            return 1;
        }

        // Start processing requests
        g_server->Run();

        LOG_INFO("=================================================");
        LOG_INFO("   gRPC Server is running on port 50051");
        LOG_INFO("   Press Ctrl+C to stop");
        LOG_INFO("=================================================");

        // Wait for server to be shut down
        g_server->Wait();

        LOG_INFO("Server shutdown complete");
        return 0;

    } catch (const std::exception& e) {
        std::cerr << "Fatal error: " << e.what() << std::endl;
        return 1;
    }
}
