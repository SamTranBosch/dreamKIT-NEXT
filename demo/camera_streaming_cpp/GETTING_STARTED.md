# Getting Started with Camera Streaming C++ DDS

This guide will help you quickly get started with the camera streaming system.

## Quick Start

### 1. Build the Base Image (One-time setup)

The base image contains CycloneDDS and all dependencies. You only need to build this once:

```bash
cd /home/sdv-orin/working/tmp/camera_streaming_cpp
./build_base.sh
```

This will create the `cyclonedds-base:latest` image (~1-2 GB). This process takes about 10-15 minutes on the first run.

### 2. Build the Application Images

```bash
docker compose build
```

This builds both the publisher and subscriber images using the base image. Much faster than building from scratch!

### 3. Run the System

```bash
docker compose up
```

This starts both the publisher (capturing from camera) and subscriber (receiving frames via DDS).

To run in detached mode:

```bash
docker compose up -d
```

To stop:

```bash
docker compose down
```

## Testing the System

We provide an automated test script that:
1. Builds the base image (if needed)
2. Builds the application images
3. Runs both publisher and subscriber for 10 seconds
4. Reports success/failure

```bash
./test_system.sh
```

To skip rebuilding the base image:

```bash
BUILD_BASE=false ./test_system.sh
```

## Project Components

### 1. Base Docker Image (Dockerfile.cyclonedds-base)

Contains:
- Ubuntu 22.04
- OpenCV 4.x
- Qt5 (Core, Gui, Widgets, Qml, Quick)
- CycloneDDS
- CycloneDDS C++ bindings
- IDL compiler (idlc)

**Why?** Building CycloneDDS takes time. By creating a base image, we avoid rebuilding it every time.

### 2. Publisher (C++)

**File:** `publisher/camera_publisher.cpp`

- Captures frames from camera using OpenCV
- Publishes via CycloneDDS
- Configurable camera ID and duration

**Usage:**
```bash
./build/camera_publisher --camera 0 --duration 30
```

### 3. Subscriber (C++ with Qt Widgets)

**File:** `subscriber/camera_subscriber.cpp`

- Receives frames via CycloneDDS
- Displays using Qt Widgets
- Shows FPS, resolution, and frame count

**Usage:**
```bash
./build/camera_subscriber --duration 30
./build/camera_subscriber --no-display  # Headless mode
```

### 4. Subscriber (C++ with QML) - NEW!

**Files:**
- `subscriber/camera_subscriber_qml.cpp`
- `subscriber/main.qml`

Modern QML-based UI with:
- Beautiful dark theme
- Real-time FPS counter
- Connection status indicator
- Animated UI elements
- Frame count and timestamp display

**Usage:**
```bash
./build/camera_subscriber_qml --duration 30
```

### 5. DDS Message Definition

**File:** `idl/CameraImage.idl`

Defines the message structure for camera frames:
```idl
module CameraStreaming {
    struct CameraImage {
        long long timestamp;
        long width;
        long height;
        long channels;
        sequence<octet> data;
    };
};
```

## Build Scripts

### build_base.sh
Builds the CycloneDDS base Docker image. Run this once, or when you need to update the base dependencies.

### build.sh
Builds the project locally (non-Docker). Requires CycloneDDS, OpenCV, and Qt5 to be installed on your system.

### test_system.sh
Automated testing script that builds and tests the entire system.

## Architecture

```
┌─────────────────┐     DDS Topic        ┌──────────────────┐
│   Publisher     │ ══════════════════>  │   Subscriber     │
│   (C++)         │  "CameraImageTopic"  │  (C++ + Qt/QML)  │
│                 │                       │                  │
│ - OpenCV        │                       │ - DDS Client     │
│ - DDS Publisher │                       │ - Qt Display     │
│ - Camera Input  │                       │ - Frame Viewer   │
└─────────────────┘                       └──────────────────┘
```

## Docker Images

1. **cyclonedds-base:latest** - Base image with all dependencies
2. **camera_publisher_cpp** - Publisher application
3. **camera_subscriber_cpp** - Subscriber application

## Environment Variables

### DDS Configuration

- `CYCLONEDDS_URI`: Path to DDS configuration file (default: `file:///app/cyclonedds.xml`)

### Qt Configuration

- `QT_QPA_PLATFORM`: Qt platform abstraction (set to `offscreen` for headless mode)

## Troubleshooting

### Camera not found

Make sure `/dev/video0` exists and is accessible:
```bash
ls -l /dev/video*
```

In Docker, ensure the device is passed:
```yaml
devices:
  - /dev/video0:/dev/video0
```

### DDS communication issues

- Ensure both containers are on the same network
- Check firewall settings
- Verify `CYCLONEDDS_URI` is set correctly

### Build failures

If the base image build fails:
1. Check internet connection (downloads CycloneDDS from GitHub)
2. Ensure Docker has enough disk space
3. Try building with `--no-cache`:
   ```bash
   docker build --no-cache -f Dockerfile.cyclonedds-base -t cyclonedds-base:latest .
   ```

## Performance Tips

1. **Use the base image**: Always build `cyclonedds-base` first to avoid rebuilding dependencies
2. **Adjust resolution**: Modify publisher resolution in `camera_publisher.cpp` (default: 640x480)
3. **Network optimization**: Use wired network for better performance
4. **Frame rate**: Default target is ~30 FPS, adjust sleep duration if needed

## Next Steps

1. ✅ Build base image: `./build_base.sh`
2. ✅ Build applications: `docker compose build`
3. ✅ Test system: `./test_system.sh`
4. ✅ Run system: `docker compose up`

For more details, see the main [README.md](README.md).
