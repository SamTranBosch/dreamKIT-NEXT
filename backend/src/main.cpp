/**
 * @file main.cpp
 * @brief Main entry point for dreamKIT Backend Server
 * @version 1.0.0
 * @date 2025-10-20
 */

#include "utils/logger.h"
#include "utils/config_manager.h"
#include <csignal>
#include <iostream>
#include <thread>
#include <chrono>

namespace {
    volatile std::sig_atomic_t g_signal_status = 0;
}

void signal_handler(int signal) {
    g_signal_status = signal;
    std::cout << "Received signal " << signal << ", shutting down..." << std::endl;
}

int main(int argc, char** argv) {
    try {
        // Initialize logger
        dreamkit::utils::Logger::Initialize("dreamkit-backend", "info");

        LOG_INFO("=================================================");
        LOG_INFO("   dreamKIT Backend Server v1.0.0");
        LOG_INFO("   NVIDIA Jetson Orin Optimized");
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

        LOG_INFO("Server initialized successfully");
        LOG_INFO("=================================================");
        LOG_INFO("   Server is running (demo mode)");
        LOG_INFO("   Press Ctrl+C to stop");
        LOG_INFO("=================================================");

        // Main loop
        while (g_signal_status == 0) {
            std::this_thread::sleep_for(std::chrono::seconds(1));
        }

        LOG_INFO("Server shutdown complete");
        return 0;

    } catch (const std::exception& e) {
        std::cerr << "Fatal error: " << e.what() << std::endl;
        return 1;
    }
}
