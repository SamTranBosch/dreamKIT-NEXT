# Camera Streaming DDS - Testing Guide

## Overview

This guide covers testing the camera streaming application in different scenarios, particularly for VirtualBox and headless environments where real camera hardware is not available.

## Problem Statement

- **No `/dev/video0`**: VirtualBox VMs don't have real camera devices
- **Subscriber fails on startup**: Qt platform issues and missing XDG_RUNTIME_DIR
- **Exit code 137**: Process killed due to OOM or signal issues

## Solutions Implemented

### 1. Support for Video File Input

The publisher now supports reading from video files instead of just cameras:

```bash
./camera_publisher --file /path/to/video.mp4
./camera_publisher --camera 0  # Real camera
```

**Modified file**: `publisher/camera_publisher.cpp`
- Added `--file` argument support
- Accepts both device indices (cameras) and file paths

### 2. Proper Headless Configuration

The subscriber now properly runs in headless mode:

**Modified file**: `Dockerfile.subscriber`
- Created `/tmp/xdg_runtime` directory with proper permissions
- Set `XDG_RUNTIME_DIR=/tmp/xdg_runtime` environment variable
- Removed conflicting `--no-display` flag
- Allows `QT_QPA_PLATFORM` to be overridden

## Testing Scenarios

### Scenario 1: Test with Synthetic Video (RECOMMENDED)

Best for VirtualBox and CI/CD environments.

**Step 1: Generate test video**
```bash
cd /home/developer/workspace/dreamKIT-NEXT/demo/camera_streaming_cpp
./generate_test_video.sh test_video.mp4 640 480 30 60
```

Alternative with ffmpeg directly:
```bash
ffmpeg -f lavfi -i testsrc=s=640x480:d=60 -pix_fmt yuv420p test_video.mp4
```

**Step 2: Run with test compose file**
```bash
docker compose -f docker-compose.test.yml build
docker compose -f docker-compose.test.yml up
```

Expected output:
```
camera_publisher_cpp  | Opened video file: /app/test_video.mp4
camera_publisher_cpp  | Published 30 frames
camera_subscriber_cpp | DDS Subscriber initialized. Subscribed to topic: CameraImageTopic
camera_subscriber_cpp | Received frame #1: 640x480, 3 channels
```

### Scenario 2: Headless Mode (Current Default)

For server environments with no display.

```bash
docker compose -f docker-compose.headless.yml build
docker compose -f docker-compose.headless.yml up
```

This uses:
- `QT_QPA_PLATFORM=offscreen` - No GUI rendering
- `XDG_RUNTIME_DIR=/tmp/xdg_runtime` - Proper Qt environment

### Scenario 3: With X11 Display (Desktop Only)

For machines with X11 display.

```bash
docker compose build
docker compose up
```

This uses the default `docker-compose.yml` which expects:
- `DISPLAY` environment variable set
- X11 socket mounted at `/tmp/.X11-unix`
- GPU device mounted at `/dev/dri`

## Key Changes Summary

| File | Change | Reason |
|------|--------|--------|
| `publisher/camera_publisher.cpp` | Added `--file` argument | Support video files for testing |
| `Dockerfile.subscriber` | Create `XDG_RUNTIME_DIR` | Fix Qt runtime errors |
| `Dockerfile.subscriber` | Remove `--no-display` flag | Allow proper headless operation |
| `docker-compose.yml` | Added comments | Document video file usage |
| `docker-compose.headless.yml` | Created | Optimize for server environments |
| `docker-compose.test.yml` | Created | Test with synthetic video |
| `generate_test_video.sh` | Created | Easy video generation |

## Building and Running

### Build only (no rebuild):
```bash
docker compose -f docker-compose.test.yml build --no-cache
```

### Run with logs:
```bash
docker compose -f docker-compose.test.yml up --force-recreate
```

### View logs from running containers:
```bash
docker compose -f docker-compose.test.yml logs -f camera_publisher_cpp
docker compose -f docker-compose.test.yml logs -f camera_subscriber_cpp
```

### Stop containers:
```bash
docker compose -f docker-compose.test.yml down
```

## Troubleshooting

### Publisher: "Could not open camera 0"
- **VirtualBox**: Expected. Use `--file` argument with a test video instead.
- **Physical machine**: Enable camera in BIOS or pass through USB camera

### Subscriber: "This plugin does not support propagateSizeHints()"
- **Solution**: This is a Qt warning in headless mode. It's normal and non-fatal.

### Subscriber: Exit code 137
- **Cause**: Process was killed (OOM or signal)
- **Solution**: Ensure `XDG_RUNTIME_DIR` is properly set in Dockerfile (already fixed)

### No frames received
- **Check publisher**: `docker compose logs camera_publisher_cpp | grep -i "published"`
- **Check subscriber**: `docker compose logs camera_subscriber_cpp | grep -i "received"`
- **Verify DDS network**: Both containers should be on `dds_network` bridge

## Video File Specifications

The publisher expects video files with:
- **Format**: MP4, AVI, MOV, or any OpenCV-supported codec
- **Resolution**: Any (will be read as-is)
- **Frame rate**: Any (publisher will match or loop if file ends)
- **Codec**: H.264, MJPEG, etc. (OpenCV dependent)

## Next Steps

1. **For real camera testing**: Pass USB camera to VirtualBox or use physical machine
2. **For production**: Use `docker-compose.yml` with actual camera on Linux/desktop
3. **For CI/CD**: Use `docker-compose.test.yml` with synthetic video
4. **For headless server**: Use `docker-compose.headless.yml`
