#!/bin/bash
# Setup script for camera streaming with Protobuf and DDS

echo "Installing Python dependencies..."
pip install -r requirements.txt

echo ""
echo "Generating Protobuf Python code..."
protoc -I=. --python_out=. proto/camera_frame.proto

echo ""
echo "Setup complete!"
echo ""
echo "To test the system:"
echo "  1. Terminal 1: python3 camera_publisher_dds.py"
echo "  2. Terminal 2: python3 camera_subscriber_dds.py"
