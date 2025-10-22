#!/bin/bash

set -e

echo "=================================="
echo "Building CycloneDDS Base Image"
echo "=================================="
echo ""

# Build the base image
docker build -f Dockerfile.cyclonedds-base -t cyclonedds-base:latest .

echo ""
echo "=================================="
echo "Base image built successfully!"
echo "=================================="
echo ""
echo "Image: cyclonedds-base:latest"
echo ""
echo "This image includes:"
echo "  - Ubuntu 22.04"
echo "  - OpenCV"
echo "  - Qt5 (Core, Gui, Widgets, Qml, Quick)"
echo "  - CycloneDDS"
echo "  - CycloneDDS C++ bindings"
echo "  - IDL compiler (idlc)"
echo ""
echo "You can now build the publisher and subscriber images."
