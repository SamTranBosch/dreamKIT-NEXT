#!/bin/bash
set -e

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

echo "Creating frontend stubs..."

# gRPC client wrapper
cat > "$PROJECT_ROOT/frontend/src/grpc/grpc_client.h" << 'HEOF'
#pragma once
#include <string>
#include <memory>

namespace dreamkit {
namespace grpc {
class GrpcClient {
public:
    bool connect(const std::string& address);
    void disconnect();
private:
    bool connected_ = false;
};
} // namespace grpc
} // namespace dreamkit
HEOF

cat > "$PROJECT_ROOT/frontend/src/grpc/grpc_client.cpp" << 'CEOF'
#include "grpc_client.h"
#include <iostream>

namespace dreamkit {
namespace grpc {
bool GrpcClient::connect(const std::string& address) {
    std::cout << "Connecting to: " << address << std::endl;
    connected_ = true;
    return true;
}

void GrpcClient::disconnect() {
    connected_ = false;
}
} // namespace grpc
} // namespace dreamkit
CEOF

# Service clients
for service in vehicle_data camera multimedia projection; do
    cat > "$PROJECT_ROOT/frontend/src/grpc/service_clients/${service}_client.h" << EOF
#pragma once

namespace dreamkit {
namespace grpc {
class $(echo $service | sed 's/_/ /g' | awk '{for(i=1;i<=NF;i++){$i=toupper(substr($i,1,1)) substr($i,2)}}1' | sed 's/ //g')Client {
public:
    $(echo $service | sed 's/_/ /g' | awk '{for(i=1;i<=NF;i++){$i=toupper(substr($i,1,1)) substr($i,2)}}1' | sed 's/ //g')Client() = default;
    ~$(echo $service | sed 's/_/ /g' | awk '{for(i=1;i<=NF;i++){$i=toupper(substr($i,1,1)) substr($i,2)}}1' | sed 's/ //g')Client() = default;
};
} // namespace grpc
} // namespace dreamkit
