#pragma once
#include <string>

namespace dreamkit {
namespace grpc {
class GrpcClient {
public:
    bool connect(const std::string& address);
    void disconnect();
};
} // namespace grpc
} // namespace dreamkit
