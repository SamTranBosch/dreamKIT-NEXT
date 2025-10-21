/**
 * @file config_manager.h
 * @brief Configuration management (stub without yaml-cpp)
 */

#pragma once
#include <string>

namespace dreamkit {
namespace utils {

class ConfigManager {
public:
    static ConfigManager& GetInstance();
    bool LoadFromFile(const std::string& file_path);
    std::string GetString(const std::string& key, const std::string& default_value = "") const;
    int GetInt(const std::string& key, int default_value = 0) const;
    bool GetBool(const std::string& key, bool default_value = false) const;
    float GetFloat(const std::string& key, float default_value = 0.0f) const;
    bool HasKey(const std::string& key) const;

private:
    ConfigManager() = default;
    ~ConfigManager() = default;
    ConfigManager(const ConfigManager&) = delete;
    ConfigManager& operator=(const ConfigManager&) = delete;
};

} // namespace utils
} // namespace dreamkit
