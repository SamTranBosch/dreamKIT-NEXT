# Camera Streaming with DDS and Protobuf

Python project for camera streaming using DDS (Data Distribution Service) and Protocol Buffers for efficient, real-time video communication.

## Architecture

```
Camera → OpenCV → Protobuf Serialization → DDS Publisher → Network
                                                              ↓
Display ← OpenCV ← Protobuf Deserialization ← DDS Subscriber ←
```

### Components

1. **Protobuf Schema** (`proto/camera_frame.proto`): Defines message structure for camera frames
2. **IDL Definition** (`proto/camera_frame.idl`): DDS type definition
3. **Publisher** (`camera_publisher_dds.py`): Captures and publishes camera frames
4. **Subscriber** (`camera_subscriber_dds.py`): Receives and displays camera frames

## Setup

### Install Dependencies

```bash
# Run setup script
bash setup.sh

# Or manually:
pip install -r requirements.txt
protoc -I=. --python_out=. proto/camera_frame.proto
```

### Dependencies

- `opencv-python`: Camera capture and image processing
- `numpy`: Array operations
- `protobuf`: Message serialization
- `cyclonedds`: DDS middleware implementation

## Usage

### Basic Camera Test

Simple camera test without DDS:
```bash
python camera_test.py
```

### DDS Publisher/Subscriber

**Terminal 1 - Publisher:**
```bash
python3 camera_publisher_dds.py
```

**Terminal 2 - Subscriber:**
```bash
python3 camera_subscriber_dds.py
```

### Advanced Options

**Publisher:**
```bash
# Different camera device
python3 camera_publisher_dds.py --camera 1

# Custom camera ID
python3 camera_publisher_dds.py --camera-id "front_camera"

# Different encoding
python3 camera_publisher_dds.py --encoding JPEG --quality 95

# With preview window
python3 camera_publisher_dds.py --preview

# Run for specific duration
python3 camera_publisher_dds.py --duration 30
```

**Subscriber:**
```bash
# Without display (headless mode)
python3 camera_subscriber_dds.py --no-display

# Save frames to disk
python3 camera_subscriber_dds.py --save-frames --output-dir ./output

# Run for specific duration
python3 camera_subscriber_dds.py --duration 30
```

### Quick Test

Run automated publisher and subscriber test:
```bash
bash test_pubsub.sh
```

## Protobuf Message Structure

```protobuf
message CameraFrame {
  FrameMetadata metadata = 1;  // Frame info
  bytes image_data = 2;        // Encoded image
  uint32 data_size = 3;        // Data size
}

message FrameMetadata {
  uint32 frame_id = 1;
  Timestamp timestamp = 2;
  string camera_id = 3;
  uint32 width = 4;
  uint32 height = 5;
  Encoding encoding = 6;  // JPEG, PNG, BGR8
}
```

## Features

- **Real-time streaming**: Low-latency camera frame distribution
- **Multiple encodings**: JPEG (compressed), PNG, or raw BGR8
- **Quality control**: Adjustable JPEG quality for bandwidth/quality tradeoff
- **Frame metadata**: Timestamps, resolution, encoding info
- **Latency monitoring**: Measure end-to-end latency
- **Frame drop detection**: Detects missing frames
- **Multiple cameras**: Support for multiple camera sources

## DDS Communication

- **Domain**: 0 (default)
- **Topic**: "CameraFrames"
- **QoS**: Default reliable communication
- **Serialization**: Protobuf messages wrapped in DDS samples

## Performance

Typical performance on Nvidia Orin:
- Resolution: 640x480
- FPS: 30
- JPEG Quality 85: ~20-40 KB/frame
- Latency: <50ms on local network

## Troubleshooting

### Check Camera Devices
```bash
ls /dev/video*
```

### Test Camera Only
```bash
python camera_test.py
```

### DDS Issues
- Ensure both publisher and subscriber use same domain (default: 0)
- Check firewall settings for UDP multicast
- Verify CycloneDDS installation: `python3 -c "import cyclonedds"`

### Protobuf Issues
- Regenerate protobuf code: `protoc -I=. --python_out=. proto/camera_frame.proto`
- Verify protobuf version: `pip show protobuf`

## Architecture Benefits

1. **Decoupling**: Publisher and subscriber run independently
2. **Scalability**: Multiple subscribers can receive same stream
3. **Reliability**: DDS provides automatic discovery and reliable delivery
4. **Efficiency**: Protobuf provides compact serialization
5. **Interoperability**: Can communicate with other DDS/Protobuf systems

## Controls

- Press 'q' to quit video windows
- Ctrl+C to interrupt processes

## Next Steps

- Add multiple camera support
- Implement H.264 hardware encoding on Orin
- Add recording functionality
- Create ROS2 bridge (ROS2 uses DDS natively)
- Add camera parameter configuration
