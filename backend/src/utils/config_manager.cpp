/**
 * @file config_manager.cpp
 * @brief Implementation of configuration manager (stub)
 */

#include "config_manager.h"
#include <fstream>

namespace dreamkit {
namespace utils {

ConfigManager& ConfigManager::GetInstance() {
    static ConfigManager instance;
    return instance;
}

bool ConfigManager::LoadFromFile(const std::string& file_path) {
    // Simple stub - just check if file exists
    std::ifstream file(file_path);
    return file.good();
}

std::string ConfigManager::GetString(const std::string& key, const std::string& default_value) const {
    return default_value;
}

int ConfigManager::GetInt(const std::string& key, int default_value) const {
    return default_value;
}

bool ConfigManager::GetBool(const std::string& key, bool default_value) const {
    return default_value;
}

float ConfigManager::GetFloat(const std::string& key, float default_value) const {
    return default_value;
}

bool ConfigManager::HasKey(const std::string& key) const {
    return false;
}

} // namespace utils
} // namespace dreamkit
