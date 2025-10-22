# Quick Start Guide

## Installation

```bash
# Install dependencies
pip install -r requirements.txt

# Generate protobuf code (already done)
protoc -I=. --python_out=. proto/camera_frame.proto
```

## Basic Test

### 1. Simple Camera Test
Test camera without messaging:
```bash
python3 camera_test.py
```

### 2. Protobuf + ZeroMQ Test (Recommended)

**Terminal 1 - Start Subscriber:**
```bash
python3 camera_subscriber_zmq.py
```

**Terminal 2 - Start Publisher:**
```bash
python3 camera_publisher_zmq.py
```

Or use the test script:
```bash
bash test_zmq.sh
```

## What's Happening?

1. **Publisher**: Captures frames from camera → Encodes as JPEG → Serializes with Protobuf → Sends via ZeroMQ
2. **Subscriber**: Receives via ZeroMQ → Deserializes Protobuf → Decodes JPEG → Displays frame

## Example Output

**Publisher:**
```
Opening camera device 0...
Camera opened: 640x480 @ 30 FPS
ZeroMQ publisher ready on tcp://*:5555

Published 48 frames | FPS: 30.0 | Size: 49.6 KB
Published 78 frames | FPS: 30.0 | Size: 50.0 KB
```

**Subscriber:**
```
ZeroMQ subscriber connected to tcp://localhost:5555
Subscribed to topic: camera_0

Received 44 frames | FPS: 30.0
Received 75 frames | FPS: 30.0
```

## Advanced Usage

### Different Camera
```bash
python3 camera_publisher_zmq.py --camera 1
```

### Custom Settings
```bash
# Publisher with high quality JPEG
python3 camera_publisher_zmq.py --encoding JPEG --quality 95

# Subscriber saving frames
python3 camera_subscriber_zmq.py --save-frames --output-dir ./my_frames
```

### Multiple Cameras
```bash
# Terminal 1: Camera 0 on port 5555
python3 camera_publisher_zmq.py --camera 0 --camera-id cam0 --port 5555

# Terminal 2: Camera 1 on port 5556
python3 camera_publisher_zmq.py --camera 1 --camera-id cam1 --port 5556

# Terminal 3: Subscribe to cam0
python3 camera_subscriber_zmq.py --port 5555 --camera-id cam0

# Terminal 4: Subscribe to cam1
python3 camera_subscriber_zmq.py --port 5556 --camera-id cam1
```

## Troubleshooting

### Camera not found
```bash
ls /dev/video*  # Check available cameras
```

### No frames received
- Start subscriber first (before publisher)
- Check firewall settings
- Verify same port/camera-id on both sides

### Import errors
```bash
# Ensure protobuf is compatible version
pip install "protobuf==3.20.3"
```

## Next Steps

1. Read [ARCHITECTURE.md](ARCHITECTURE.md) for detailed design
2. Read [README.md](README.md) for full documentation
3. Try DDS version (see [INSTALL_DDS.md](INSTALL_DDS.md))
