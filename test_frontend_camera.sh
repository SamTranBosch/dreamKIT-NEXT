#!/bin/bash
# dreamKIT Frontend Camera Test Script
# Date: 2025-10-21
# Purpose: Build and test frontend camera client with backend

set -e

echo "╔════════════════════════════════════════════════════════╗"
echo "║   dreamKIT Frontend Camera Test Script                ║"
echo "╚════════════════════════════════════════════════════════╝"
echo ""

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Step 1: Check prerequisites
echo "Step 1: Checking prerequisites..."
echo "─────────────────────────────────────────────────────────"

# Check if gRPC++ is installed
if pkg-config --exists grpc++; then
    echo -e "${GREEN}✓${NC} gRPC++ found: $(pkg-config --modversion grpc++)"
else
    echo -e "${RED}✗${NC} gRPC++ not found"
    echo "  Please install: sudo apt-get install libgrpc++-dev libprotobuf-dev protobuf-compiler-grpc"
    exit 1
fi

# Check if Qt6 is available
if [ -d "/usr/local/Qt-6.6.0" ]; then
    echo -e "${GREEN}✓${NC} Qt6 found: /usr/local/Qt-6.6.0"
    export PATH=/usr/local/Qt-6.6.0/bin:$PATH
    export CMAKE_PREFIX_PATH=/usr/local/Qt-6.6.0
else
    echo -e "${RED}✗${NC} Qt6 not found at /usr/local/Qt-6.6.0"
    exit 1
fi

# Check if backend is running
if docker ps | grep -q dreamkit-backend-grpc-test; then
    echo -e "${GREEN}✓${NC} Backend container is running"
else
    echo -e "${YELLOW}!${NC} Backend container not running, starting it..."
    docker run -d --name dreamkit-backend-grpc-test \
        --device=/dev/video0 \
        --device=/dev/video1 \
        -p 50051:50051 \
        dreamkit/backend:jetson-grpc
    sleep 2
    echo -e "${GREEN}✓${NC} Backend started"
fi

echo ""

# Step 2: Build frontend
echo "Step 2: Building frontend..."
echo "─────────────────────────────────────────────────────────"

cd frontend

# Clean previous build
if [ -d "build_simple" ]; then
    echo "Cleaning previous build..."
    rm -rf build_simple
fi

mkdir -p build_simple
cd build_simple

# Configure with CMake
echo "Configuring with CMake..."
cmake -DCMAKE_BUILD_TYPE=Release \
      -DCMAKE_PREFIX_PATH=/usr/local/Qt-6.6.0 \
      -f ../CMakeLists_camera_simple.txt \
      .. 2>&1 | tee cmake_output.log

if [ $? -eq 0 ]; then
    echo -e "${GREEN}✓${NC} CMake configuration successful"
else
    echo -e "${RED}✗${NC} CMake configuration failed"
    echo "Check cmake_output.log for details"
    exit 1
fi

# Build
echo "Building frontend..."
make -j$(nproc) 2>&1 | tee make_output.log

if [ $? -eq 0 ]; then
    echo -e "${GREEN}✓${NC} Build successful"
else
    echo -e "${RED}✗${NC} Build failed"
    echo "Check make_output.log for details"
    exit 1
fi

echo ""

# Step 3: Test frontend
echo "Step 3: Testing frontend..."
echo "─────────────────────────────────────────────────────────"

if [ -f "dreamkit-camera-test" ]; then
    echo -e "${GREEN}✓${NC} Frontend executable found"

    echo ""
    echo "Starting frontend camera test..."
    echo "Press Ctrl+C to stop"
    echo ""

    # Run frontend
    ./dreamkit-camera-test localhost:50051
else
    echo -e "${RED}✗${NC} Frontend executable not found"
    exit 1
fi

echo ""
echo "╔════════════════════════════════════════════════════════╗"
echo "║   Test Complete                                        ║"
echo "╚════════════════════════════════════════════════════════╝"
