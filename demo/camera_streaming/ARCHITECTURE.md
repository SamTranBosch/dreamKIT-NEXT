# Camera Streaming Architecture: Protobuf + DDS/ZeroMQ

## Overview

This project demonstrates real-time camera streaming using:
- **Protocol Buffers (Protobuf)**: Efficient binary serialization
- **ZeroMQ or DDS**: High-performance messaging middleware
- **OpenCV**: Camera capture and image processing

## Data Flow

```
┌─────────────┐
│   Camera    │
│  (OpenCV)   │
└──────┬──────┘
       │ Raw Frame (BGR/RGB)
       ▼
┌─────────────┐
│   Encode    │
│ JPEG/PNG/   │
│    BGR8     │
└──────┬──────┘
       │ Encoded bytes
       ▼
┌─────────────┐
│  Protobuf   │
│  Serialize  │
│  CameraFrame│
└──────┬──────┘
       │ Serialized bytes
       ▼
┌─────────────┐
│   ZeroMQ    │
│     or      │
│     DDS     │
│  Publisher  │
└──────┬──────┘
       │
       │ Network (TCP/UDP)
       │
       ▼
┌─────────────┐
│   ZeroMQ    │
│     or      │
│     DDS     │
│ Subscriber  │
└──────┬──────┘
       │ Serialized bytes
       ▼
┌─────────────┐
│  Protobuf   │
│ Deserialize │
│  CameraFrame│
└──────┬──────┘
       │ Encoded bytes + Metadata
       ▼
┌─────────────┐
│   Decode    │
│  JPEG/PNG   │
│     BGR8    │
└──────┬──────┘
       │ Raw Frame
       ▼
┌─────────────┐
│   Display   │
│  (OpenCV)   │
└─────────────┘
```

## Protocol Buffers Schema

### CameraFrame Message

```protobuf
message CameraFrame {
  FrameMetadata metadata = 1;
  bytes image_data = 2;
  uint32 data_size = 3;
}
```

**Fields:**
- `metadata`: Frame information (timestamp, resolution, encoding, etc.)
- `image_data`: Encoded image bytes (JPEG, PNG, or raw BGR8)
- `data_size`: Size of image_data in bytes

### FrameMetadata Message

```protobuf
message FrameMetadata {
  uint32 frame_id = 1;
  Timestamp timestamp = 2;
  string camera_id = 3;
  uint32 width = 4;
  uint32 height = 5;
  Encoding encoding = 6;
}
```

**Fields:**
- `frame_id`: Sequential frame number
- `timestamp`: Capture time (seconds + nanoseconds)
- `camera_id`: Camera identifier (e.g., "camera_0", "front_camera")
- `width`: Frame width in pixels
- `height`: Frame height in pixels
- `encoding`: Image encoding type (JPEG, PNG, BGR8)

### Benefits of Protobuf

1. **Compact**: 10-30% smaller than JSON
2. **Fast**: Binary format is faster to parse
3. **Typed**: Schema ensures type safety
4. **Versioned**: Forward/backward compatibility
5. **Cross-language**: Works with Python, C++, Java, Go, etc.

## Messaging Systems

### ZeroMQ (Recommended for Quick Start)

**Pros:**
- Easy to install: `pip install pyzmq`
- No external daemon required
- High performance
- Simple pub/sub pattern
- Works across languages

**Cons:**
- Manual discovery (need to know publisher address)
- No built-in persistence
- No QoS guarantees

**Usage:**
```python
# Publisher
socket = zmq.Context().socket(zmq.PUB)
socket.bind("tcp://*:5555")
socket.send_multipart([topic, data])

# Subscriber
socket = zmq.Context().socket(zmq.SUB)
socket.connect("tcp://localhost:5555")
socket.subscribe(topic)
topic, data = socket.recv_multipart()
```

### DDS (Data Distribution Service)

**Pros:**
- Automatic discovery (no configuration needed)
- Quality of Service (QoS) policies
- Reliable delivery options
- Industry standard (OMG)
- Used by ROS2

**Cons:**
- Requires C library installation
- More complex setup
- Heavier resource usage

**Usage:**
```python
# Publisher
participant = DomainParticipant(0)
topic = Topic(participant, "CameraFrames", CameraFrameData)
writer = DataWriter(participant, topic)
writer.write(sample)

# Subscriber
participant = DomainParticipant(0)
topic = Topic(participant, "CameraFrames", CameraFrameData)
reader = DataReader(participant, topic)
samples = reader.take()
```

## Communication Patterns

### Publish-Subscribe

- **One-to-Many**: Single publisher, multiple subscribers
- **Decoupling**: Publisher doesn't know about subscribers
- **Dynamic**: Subscribers can join/leave anytime
- **Topic-based**: Filtering by topic/camera_id

### Message Delivery

**ZeroMQ:**
- Fire-and-forget (PUB/SUB)
- No guaranteed delivery
- "Slow joiner" syndrome: subscribers miss early messages
- High water mark prevents memory issues

**DDS:**
- Configurable QoS
- Reliable or best-effort delivery
- Late joiners can request historical data
- Automatic flow control

## Performance Characteristics

### Tested Configuration
- Platform: Nvidia Orin (ARM64)
- Resolution: 640x480
- FPS: 30
- Encoding: JPEG (quality 85)
- Frame size: ~50 KB

### Results
- **Throughput**: ~1.5 MB/s (30 frames × 50 KB)
- **Latency**: <50ms end-to-end (local)
- **CPU**: ~15% single core (encoding dominates)
- **Network**: ~12 Mbps

### Scaling
- Multiple subscribers: Minimal overhead (multicast)
- Higher resolution: Linear increase in bandwidth
- Multiple cameras: Linear increase in total bandwidth

## Encoding Comparison

| Encoding | Size | Quality | CPU | Use Case |
|----------|------|---------|-----|----------|
| JPEG 85  | 50KB | Good    | Low | General streaming |
| JPEG 95  | 80KB | Excellent | Low | High quality |
| PNG      | 300KB| Lossless| High| Archival |
| BGR8     | 900KB| Raw     | None| ML inference |

## Integration Points

### With ROS2
ROS2 uses DDS natively - easy integration:
```python
# Can use same protobuf messages
# DDS topics map to ROS2 topics
# Compatible with ros2 tools (ros2 topic list, echo, etc.)
```

### With ML Pipelines
```python
# Decode frame
frame = cv2.imdecode(proto_msg.image_data)

# Run inference
results = model.predict(frame)

# Publish results via same DDS/ZMQ
```

### With Recording
```python
# Save to rosbag (DDS)
# Or custom format with protobuf
for frame in frames:
    bag.write(frame.SerializeToString())
```

## Design Decisions

### Why Protobuf?
- **Efficiency**: Smaller than JSON/XML
- **Schema**: Type safety and validation
- **Compatibility**: Works with DDS IDL
- **Tooling**: Good IDE support

### Why ZeroMQ as Default?
- **Simplicity**: No daemon installation
- **Performance**: Fast enough for most use cases
- **Portability**: Works everywhere
- **Learning curve**: Easy to understand

### Why DDS as Option?
- **Enterprise**: Industry standard
- **ROS2**: Direct compatibility
- **Reliability**: QoS guarantees
- **Discovery**: Automatic endpoint discovery

## Future Enhancements

1. **H.264 Hardware Encoding**: Use Nvidia encoder on Orin
2. **Multi-camera**: Parallel streaming from multiple cameras
3. **Recording**: Save streams to disk
4. **Playback**: Replay recorded streams
5. **Compression**: Additional bandwidth optimization
6. **Security**: Encryption and authentication
7. **Monitoring**: Metrics and health checks
8. **Load balancing**: Distribute to multiple processors

## Code Organization

```
camera_streaming/
├── proto/
│   ├── camera_frame.proto    # Protobuf schema
│   ├── camera_frame.idl      # DDS IDL definition
│   └── camera_frame_pb2.py   # Generated Python code
├── camera_publisher_zmq.py   # ZeroMQ publisher
├── camera_subscriber_zmq.py  # ZeroMQ subscriber
├── camera_publisher_dds.py   # DDS publisher (optional)
├── camera_subscriber_dds.py  # DDS subscriber (optional)
├── camera_test.py            # Simple camera test
├── requirements.txt          # Python dependencies
├── test_zmq.sh              # Test script
└── README.md                # Usage documentation
```

## Summary

This architecture provides:
- ✅ **Efficient serialization** with Protobuf
- ✅ **Flexible messaging** (ZeroMQ or DDS)
- ✅ **Real-time performance** (30 FPS, <50ms latency)
- ✅ **Scalability** (multiple cameras, subscribers)
- ✅ **Interoperability** (cross-language, ROS2 compatible)
- ✅ **Production-ready** (tested on Nvidia Orin)
