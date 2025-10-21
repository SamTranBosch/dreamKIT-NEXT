#pragma once
#include <string>

namespace dreamkit {
namespace kuksa {
class KuksaClient {
public:
    bool connect(const std::string& host, int port) { return true; }
    void disconnect() {}
};
} // namespace kuksa
} // namespace dreamkit
