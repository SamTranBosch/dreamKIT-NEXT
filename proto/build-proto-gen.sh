#!/bin/bash
# Build script for proto generation Docker image
# This should be run whenever proto/services.proto is updated

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

echo "Building proto generation Docker image..."
echo "Project root: $PROJECT_ROOT"
echo "Proto directory: $SCRIPT_DIR"

cd "$SCRIPT_DIR"

# Build the proto generation image
docker build \
    -f Dockerfile.proto-gen \
    -t dreamkit/proto-gen:latest \
    .

echo ""
echo "✓ Proto generation image built successfully!"
echo ""
echo "Image: dreamkit/proto-gen:latest"
echo ""
echo "This image contains pre-generated C++ gRPC and Protobuf files from services.proto"
echo "Now you can rebuild frontend and backend images - they will use the pre-generated files."
echo ""
echo "To rebuild frontend: cd $PROJECT_ROOT && docker build -f frontend/Dockerfile.simple -t dreamkit/frontend:camera-test ."
echo "To rebuild backend:  cd $PROJECT_ROOT && docker build -f backend/Dockerfile.jetson-grpc -t dreamkit/backend:grpc ."
