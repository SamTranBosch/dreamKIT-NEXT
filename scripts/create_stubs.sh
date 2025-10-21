#!/bin/bash
# Script to create stub implementation files

set -e

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# Backend service stubs
SERVICES=(
    "camera_service_impl"
    "multimedia_service_impl"
    "bluetooth_service_impl"
    "radio_service_impl"
    "projection_service_impl"
    "streaming_service_impl"
    "system_service_impl"
)

echo "Creating backend service stubs..."
for service in "${SERVICES[@]}"; do
    SERVICE_DIR="$PROJECT_ROOT/backend/src/server/services"

    # Header
    cat > "$SERVICE_DIR/${service}.h" << EOF
#pragma once
#include "services.grpc.pb.h"

namespace dreamkit {
namespace server {
class $(echo $service | sed 's/_/ /g' | awk '{for(i=1;i<=NF;i++){$i=toupper(substr($i,1,1)) substr($i,2)}}1' | sed 's/ //g') final {
public:
    $(echo $service | sed 's/_/ /g' | awk '{for(i=1;i<=NF;i++){$i=toupper(substr($i,1,1)) substr($i,2)}}1' | sed 's/ //g')() = default;
    ~$(echo $service | sed 's/_/ /g' | awk '{for(i=1;i<=NF;i++){$i=toupper(substr($i,1,1)) substr($i,2)}}1' | sed 's/ //g')() = default;
};
} // namespace server
} // namespace dreamkit
EOF

    # Source
    cat > "$SERVICE_DIR/${service}.cpp" << EOF
#include "${service}.h"
#include "../../utils/logger.h"

namespace dreamkit {
namespace server {
// Stub implementation
} // namespace server
} // namespace dreamkit
EOF

    echo "Created $service"
done

# HAL stubs
echo "Creating HAL stubs..."

# Camera
mkdir -p "$PROJECT_ROOT/backend/src/hal/camera"
cat > "$PROJECT_ROOT/backend/src/hal/camera/camera_interface.h" << 'EOF'
#pragma once
#include <vector>
#include <string>

namespace dreamkit {
namespace hal {
class CameraInterface {
public:
    virtual ~CameraInterface() = default;
    virtual bool open(const std::string& device) = 0;
    virtual std::vector<uint8_t> captureFrame() = 0;
    virtual void close() = 0;
};
} // namespace hal
} // namespace dreamkit
EOF

cat > "$PROJECT_ROOT/backend/src/hal/camera/v4l2_camera.h" << 'EOF'
#pragma once
#include "camera_interface.h"

namespace dreamkit {
namespace hal {
class V4L2Camera : public CameraInterface {
public:
    bool open(const std::string& device) override { return true; }
    std::vector<uint8_t> captureFrame() override { return {}; }
    void close() override {}
};
} // namespace hal
} // namespace dreamkit
EOF

cat > "$PROJECT_ROOT/backend/src/hal/camera/v4l2_camera.cpp" << 'EOF'
#include "v4l2_camera.h"

namespace dreamkit {
namespace hal {
// Stub implementation
} // namespace hal
} // namespace dreamkit
EOF

# Other HAL modules (audio, bluetooth, usb, radio)
for module in audio bluetooth usb radio; do
    mkdir -p "$PROJECT_ROOT/backend/src/hal/$module"

    # Interface
    cat > "$PROJECT_ROOT/backend/src/hal/$module/${module}_interface.h" << EOF
#pragma once

namespace dreamkit {
namespace hal {
class $(echo $module | awk '{print toupper(substr($0,1,1)) tolower(substr($0,2))}')Interface {
public:
    virtual ~$(echo $module | awk '{print toupper(substr($0,1,1)) tolower(substr($0,2))}')Interface() = default;
};
} // namespace hal
} // namespace dreamkit
EOF

    # Implementation stub
    touch "$PROJECT_ROOT/backend/src/hal/$module/${module}_stub.cpp"

    echo "Created HAL $module stubs"
done

# Kuksa stubs
echo "Creating Kuksa stubs..."
mkdir -p "$PROJECT_ROOT/backend/src/kuksa"
cat > "$PROJECT_ROOT/backend/src/kuksa/kuksa_client.h" << 'EOF'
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
EOF

cat > "$PROJECT_ROOT/backend/src/kuksa/kuksa_client.cpp" << 'EOF'
#include "kuksa_client.h"

namespace dreamkit {
namespace kuksa {
// Stub implementation
} // namespace kuksa
} // namespace dreamkit
EOF

cat > "$PROJECT_ROOT/backend/src/kuksa/vss_signals.h" << 'EOF'
#pragma once

namespace dreamkit {
namespace kuksa {
// VSS signal definitions
} // namespace kuksa
} // namespace dreamkit
EOF

# Multimedia stubs
echo "Creating multimedia stubs..."
for file in media_manager usb_media_scanner bluetooth_audio codec_handler; do
    cat > "$PROJECT_ROOT/backend/src/multimedia/${file}.h" << EOF
#pragma once

namespace dreamkit {
namespace multimedia {
class $(echo $file | sed 's/_/ /g' | awk '{for(i=1;i<=NF;i++){$i=toupper(substr($i,1,1)) substr($i,2)}}1' | sed 's/ //g') {
public:
    $(echo $file | sed 's/_/ /g' | awk '{for(i=1;i<=NF;i++){$i=toupper(substr($i,1,1)) substr($i,2)}}1' | sed 's/ //g')() = default;
    ~$(echo $file | sed 's/_/ /g' | awk '{for(i=1;i<=NF;i++){$i=toupper(substr($i,1,1)) substr($i,2)}}1' | sed 's/ //g')() = default;
};
} // namespace multimedia
} // namespace dreamkit
EOF

    cat > "$PROJECT_ROOT/backend/src/multimedia/${file}.cpp" << EOF
#include "${file}.h"

namespace dreamkit {
namespace multimedia {
// Stub implementation
} // namespace multimedia
} // namespace dreamkit
EOF
done

# Projection stubs
echo "Creating projection stubs..."
for file in projection_manager carplay_handler android_auto_handler; do
    cat > "$PROJECT_ROOT/backend/src/projection/${file}.h" << EOF
#pragma once

namespace dreamkit {
namespace projection {
class $(echo $file | sed 's/_/ /g' | awk '{for(i=1;i<=NF;i++){$i=toupper(substr($i,1,1)) substr($i,2)}}1' | sed 's/ //g') {
public:
    $(echo $file | sed 's/_/ /g' | awk '{for(i=1;i<=NF;i++){$i=toupper(substr($i,1,1)) substr($i,2)}}1' | sed 's/ //g')() = default;
    ~$(echo $file | sed 's/_/ /g' | awk '{for(i=1;i<=NF;i++){$i=toupper(substr($i,1,1)) substr($i,2)}}1' | sed 's/ //g')() = default;
};
} // namespace projection
} // namespace dreamkit
EOF

    cat > "$PROJECT_ROOT/backend/src/projection/${file}.cpp" << EOF
#include "${file}.h"

namespace dreamkit {
namespace projection {
// Stub implementation
} // namespace projection
} // namespace dreamkit
EOF
done

# Security stubs
echo "Creating security stubs..."
for file in cert_manager auth_interceptor; do
    cat > "$PROJECT_ROOT/backend/src/security/${file}.h" << EOF
#pragma once

namespace dreamkit {
namespace security {
class $(echo $file | sed 's/_/ /g' | awk '{for(i=1;i<=NF;i++){$i=toupper(substr($i,1,1)) substr($i,2)}}1' | sed 's/ //g') {
public:
    $(echo $file | sed 's/_/ /g' | awk '{for(i=1;i<=NF;i++){$i=toupper(substr($i,1,1)) substr($i,2)}}1' | sed 's/ //g')() = default;
    ~$(echo $file | sed 's/_/ /g' | awk '{for(i=1;i<=NF;i++){$i=toupper(substr($i,1,1)) substr($i,2)}}1' | sed 's/ //g')() = default;
};
} // namespace security
} // namespace dreamkit
EOF

    cat > "$PROJECT_ROOT/backend/src/security/${file}.cpp" << EOF
#include "${file}.h"

namespace dreamkit {
namespace security {
// Stub implementation
} // namespace security
} // namespace dreamkit
EOF
done

echo "All backend stubs created successfully!"
