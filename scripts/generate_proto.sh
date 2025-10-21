#!/bin/bash
# Script to generate proto files using Docker and copy to local directories

set -e

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

echo "=========================================="
echo "   dreamKIT Proto Generator"
echo "=========================================="

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}[1/4]${NC} Building proto-builder Docker image..."
docker build -f Dockerfile.proto -t dreamkit/proto-builder:latest . --target proto-builder

echo -e "${BLUE}[2/4]${NC} Extracting generated proto files..."
# Create output directories
mkdir -p "$PROJECT_ROOT/backend/generated/include"
mkdir -p "$PROJECT_ROOT/backend/generated/src"
mkdir -p "$PROJECT_ROOT/frontend/generated/include"
mkdir -p "$PROJECT_ROOT/frontend/generated/src"

# Extract from Docker image
CONTAINER_ID=$(docker create dreamkit/proto-builder:latest)
docker cp "$CONTAINER_ID:/proto-dist/include/." "$PROJECT_ROOT/backend/generated/include/"
docker cp "$CONTAINER_ID:/proto-dist/src/." "$PROJECT_ROOT/backend/generated/src/"
docker cp "$CONTAINER_ID:/proto-dist/include/." "$PROJECT_ROOT/frontend/generated/include/"
docker cp "$CONTAINER_ID:/proto-dist/src/." "$PROJECT_ROOT/frontend/generated/src/"
docker rm "$CONTAINER_ID"

echo -e "${BLUE}[3/4]${NC} Verifying generated files..."
BACKEND_FILES="$PROJECT_ROOT/backend/generated"
if [ -f "$BACKEND_FILES/include/services.pb.h" ] && \
   [ -f "$BACKEND_FILES/include/services.grpc.pb.h" ] && \
   [ -f "$BACKEND_FILES/src/services.pb.cc" ] && \
   [ -f "$BACKEND_FILES/src/services.grpc.pb.cc" ]; then
    echo -e "${GREEN}✅ Backend proto files generated successfully${NC}"
    ls -lh "$BACKEND_FILES/include/"
    ls -lh "$BACKEND_FILES/src/"
else
    echo "❌ Error: Proto files not generated correctly"
    exit 1
fi

if [ -f "$PROJECT_ROOT/frontend/generated/include/services.pb.h" ]; then
    echo -e "${GREEN}✅ Frontend proto files generated successfully${NC}"
else
    echo "❌ Error: Frontend proto files not generated correctly"
    exit 1
fi

echo -e "${BLUE}[4/4]${NC} Creating proto library info..."
cat > "$PROJECT_ROOT/backend/generated/README.md" << 'EOF'
# Generated Proto Files

These files are auto-generated from `proto/services.proto` using the proto-builder Docker image.

## Files:
- `include/services.pb.h` - Protobuf message headers
- `include/services.grpc.pb.h` - gRPC service headers
- `src/services.pb.cc` - Protobuf message implementations
- `src/services.grpc.pb.cc` - gRPC service implementations

## Re-generation:
To regenerate these files after modifying `proto/services.proto`:
```bash
./scripts/generate_proto.sh
```

## Usage in CMake:
```cmake
include_directories(${CMAKE_SOURCE_DIR}/generated/include)
add_executable(your-app ${CMAKE_SOURCE_DIR}/generated/src/services.pb.cc ...)
```

**Do not edit these files manually - they are auto-generated!**
EOF

cp "$PROJECT_ROOT/backend/generated/README.md" "$PROJECT_ROOT/frontend/generated/README.md"

echo ""
echo -e "${GREEN}=========================================="
echo -e "   ✅ Proto Generation Complete!"
echo -e "==========================================${NC}"
echo ""
echo "Generated files location:"
echo "  Backend:  $PROJECT_ROOT/backend/generated/"
echo "  Frontend: $PROJECT_ROOT/frontend/generated/"
echo ""
echo "Next steps:"
echo "  1. Rebuild backend: cd backend/build && cmake .. && make"
echo "  2. Rebuild frontend: cd frontend/build && cmake .. && make"
