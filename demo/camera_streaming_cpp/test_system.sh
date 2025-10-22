#!/bin/bash

set -e

echo "========================================"
echo "Camera Streaming System Test Script"
echo "========================================"
echo ""

# Configuration
TEST_DURATION=10
BUILD_BASE=${BUILD_BASE:-true}

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

print_status() {
    echo -e "${GREEN}[✓]${NC} $1"
}

print_error() {
    echo -e "${RED}[✗]${NC} $1"
}

print_info() {
    echo -e "${YELLOW}[i]${NC} $1"
}

# Step 1: Build base image
if [ "$BUILD_BASE" = true ]; then
    print_info "Step 1: Building CycloneDDS base image..."
    ./build_base.sh
    print_status "Base image built successfully"
    echo ""
else
    print_info "Skipping base image build (BUILD_BASE=false)"
    echo ""
fi

# Step 2: Build application images
print_info "Step 2: Building publisher and subscriber images..."
docker-compose build
print_status "Application images built successfully"
echo ""

# Step 3: Start the system
print_info "Step 3: Starting the camera streaming system..."
print_info "Publisher and subscriber will run for ${TEST_DURATION} seconds..."
echo ""

# Update docker-compose to add duration
cat > docker-compose.test.yml <<EOF
version: '3.8'

services:
  publisher:
    build:
      context: .
      dockerfile: Dockerfile.publisher
    container_name: camera_publisher_cpp_test
    devices:
      - /dev/video0:/dev/video0
    privileged: true
    networks:
      - dds_network
    environment:
      - CYCLONEDDS_URI=file:///app/cyclonedds.xml
    command: ["/app/build/camera_publisher", "--camera", "0", "--duration", "${TEST_DURATION}"]

  subscriber:
    build:
      context: .
      dockerfile: Dockerfile.subscriber
    container_name: camera_subscriber_cpp_test
    depends_on:
      - publisher
    networks:
      - dds_network
    environment:
      - CYCLONEDDS_URI=file:///app/cyclonedds.xml
      - QT_QPA_PLATFORM=offscreen
    command: ["/app/build/camera_subscriber", "--no-display", "--duration", "${TEST_DURATION}"]

networks:
  dds_network:
    driver: bridge
EOF

# Run the test
docker-compose -f docker-compose.test.yml up --abort-on-container-exit

# Check exit codes
PUBLISHER_EXIT=$(docker inspect camera_publisher_cpp_test --format='{{.State.ExitCode}}' 2>/dev/null || echo "1")
SUBSCRIBER_EXIT=$(docker inspect camera_subscriber_cpp_test --format='{{.State.ExitCode}}' 2>/dev/null || echo "1")

echo ""
echo "========================================"
echo "Test Results"
echo "========================================"
echo ""

if [ "$PUBLISHER_EXIT" = "0" ]; then
    print_status "Publisher exited successfully (exit code: 0)"
else
    print_error "Publisher failed (exit code: $PUBLISHER_EXIT)"
fi

if [ "$SUBSCRIBER_EXIT" = "0" ]; then
    print_status "Subscriber exited successfully (exit code: 0)"
else
    print_error "Subscriber failed (exit code: $SUBSCRIBER_EXIT)"
fi

echo ""

# Cleanup
print_info "Cleaning up test containers..."
docker-compose -f docker-compose.test.yml down
rm -f docker-compose.test.yml

if [ "$PUBLISHER_EXIT" = "0" ] && [ "$SUBSCRIBER_EXIT" = "0" ]; then
    echo ""
    print_status "All tests passed!"
    echo ""
    exit 0
else
    echo ""
    print_error "Some tests failed. Check logs above."
    echo ""
    exit 1
fi
