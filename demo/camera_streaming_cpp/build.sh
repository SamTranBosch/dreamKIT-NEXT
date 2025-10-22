#!/bin/bash

set -e

echo "Building Camera Streaming C++ Project..."

# Create build directory
mkdir -p build
cd build

# Run CMake
echo "Running CMake..."
cmake ..

# Build
echo "Building project..."
make -j$(nproc)

echo "Build completed successfully!"
echo ""
echo "Executables:"
echo "  Publisher:  ./build/camera_publisher"
echo "  Subscriber: ./build/camera_subscriber"
echo ""
echo "Run publisher: ./build/camera_publisher --camera 0"
echo "Run subscriber: ./build/camera_subscriber"
