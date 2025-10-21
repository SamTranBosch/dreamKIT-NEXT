/**
 * @file logger.h
 * @brief Simple logging utility (no external dependencies)
 */

#pragma once

#include <iostream>
#include <string>
#include <sstream>
#include <ctime>
#include <iomanip>

namespace dreamkit {
namespace utils {

class Logger {
public:
    static void Initialize(const std::string& name, const std::string& level = "info") {
        instance_name_ = name;
        // Simple initialization
    }

    static void Log(const std::string& level, const std::string& message) {
        auto now = std::time(nullptr);
        auto tm = *std::localtime(&now);
        std::cout << "[" << std::put_time(&tm, "%Y-%m-%d %H:%M:%S") << "] "
                  << "[" << level << "] "
                  << "[" << instance_name_ << "] "
                  << message << std::endl;
    }

    template<typename... Args>
    static void LogFormat(const std::string& level, const std::string& fmt, Args&&... args) {
        std::ostringstream oss;
        FormatHelper(oss, fmt, std::forward<Args>(args)...);
        Log(level, oss.str());
    }

private:
    static std::string instance_name_;

    static void FormatHelper(std::ostringstream& oss, const std::string& fmt) {
        oss << fmt;
    }

    template<typename T, typename... Args>
    static void FormatHelper(std::ostringstream& oss, const std::string& fmt, T&& value, Args&&... args) {
        size_t pos = fmt.find("{}");
        if (pos != std::string::npos) {
            oss << fmt.substr(0, pos) << value;
            FormatHelper(oss, fmt.substr(pos + 2), std::forward<Args>(args)...);
        } else {
            oss << fmt;
        }
    }
};

} // namespace utils
} // namespace dreamkit

// Convenient macros
#define LOG_TRACE(...) dreamkit::utils::Logger::LogFormat("TRACE", __VA_ARGS__)
#define LOG_DEBUG(...) dreamkit::utils::Logger::LogFormat("DEBUG", __VA_ARGS__)
#define LOG_INFO(...)  dreamkit::utils::Logger::LogFormat("INFO", __VA_ARGS__)
#define LOG_WARN(...)  dreamkit::utils::Logger::LogFormat("WARN", __VA_ARGS__)
#define LOG_ERROR(...) dreamkit::utils::Logger::LogFormat("ERROR", __VA_ARGS__)
#define LOG_CRITICAL(...) dreamkit::utils::Logger::LogFormat("CRITICAL", __VA_ARGS__)
