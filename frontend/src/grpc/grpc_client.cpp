#include "grpc_client.h"
#include <iostream>

namespace dreamkit {
namespace grpc {
bool GrpcClient::connect(const std::string& address) {
    std::cout << "Connecting to: " << address << std::endl;
    return true;
}
void GrpcClient::disconnect() {}
} // namespace grpc
} // namespace dreamkit
