# Camera Streaming Application - Deployment Guide

This guide explains how to build and run the camera streaming application in various deployment scenarios.

## Overview

The application has been refactored to support:
- **Separate Docker builds**: Publisher and Subscriber can be built independently
- **Hardware testing**: Full X11/display support for real hardware with cameras
- **Headless operation**: For server environments without GUI
- **Flexible configuration**: Build options and docker-compose profiles

## Build System Architecture

### CMake Build Options

The `CMakeLists.txt` now supports these options:

```bash
# Default: Build both publisher and subscriber
cmake -DBUILD_PUBLISHER=ON -DBUILD_SUBSCRIBER=ON -DBUILD_SUBSCRIBER_QML=OFF ..

# Publisher only (minimal dependencies)
cmake -DBUILD_PUBLISHER=ON -DBUILD_SUBSCRIBER=OFF -DBUILD_SUBSCRIBER_QML=OFF ..

# Subscriber only (with Qt5 GUI)
cmake -DBUILD_PUBLISHER=OFF -DBUILD_SUBSCRIBER=ON -DBUILD_SUBSCRIBER_QML=OFF ..

# QML Subscriber (full Qt5/QML with advanced UI)
cmake -DBUILD_PUBLISHER=OFF -DBUILD_SUBSCRIBER=OFF -DBUILD_SUBSCRIBER_QML=ON ..
```

### Dockerfiles

- **Dockerfile.publisher**: Builds only the camera publisher
- **Dockerfile.subscriber**: Builds only the basic subscriber with Qt5 GUI
- **Dockerfile.subscriber.qml**: Builds the advanced QML-based subscriber
- **Dockerfile.cyclonedds-base**: Base image with CycloneDDS and all dependencies

## Deployment Scenarios

### 1. Hardware Testing with X11 Display

**Use Case**: Local development with camera hardware and desktop GUI

```bash
# Default docker-compose.yml supports this
docker compose up

# With QML UI enabled (optional)
docker compose --profile qml up
```

**Requirements**:
- X11 display server running on host
- Camera device at `/dev/video0` (or `/dev/video1`, `/dev/video2`)
- DRI device for GPU acceleration

**Features**:
- Publisher streams camera frames via DDS
- Subscriber displays frames in Qt GUI window
- Full error handling and restart policies

**Environment**:
```bash
export DISPLAY=:0  # Set your display number
docker compose up
```

### 2. Headless Server Operation

**Use Case**: Production server without GUI, logs sent to monitoring

```bash
docker compose -f docker-compose.headless.yml up
```

**Features**:
- No X11 display needed
- Optimized logging (json-file driver with rotation)
- Publisher streams camera frames
- Subscriber processes frames in background (no display)
- Perfect for edge computing/embedded systems

**Configuration**:
```bash
# Run in background with logging
docker compose -f docker-compose.headless.yml up -d

# View logs
docker compose -f docker-compose.headless.yml logs -f publisher
docker compose -f docker-compose.headless.yml logs -f subscriber
```

### 3. Individual Container Building

**For CI/CD pipelines** - build containers separately:

```bash
# Build only publisher
docker build -f Dockerfile.publisher -t camera-publisher:latest .

# Build only subscriber
docker build -f Dockerfile.subscriber -t camera-subscriber:latest .

# Build only QML subscriber
docker build -f Dockerfile.subscriber.qml -t camera-subscriber-qml:latest .
```

**Advantages**:
- Faster rebuild times (don't rebuild what hasn't changed)
- Smaller image sizes (only necessary dependencies)
- Better for multi-stage CI/CD pipelines

## Configuration

### Camera Selection

```bash
# In docker-compose.yml, modify the publisher service:
environment:
  - CAMERA_INDEX=0  # Change to 1, 2, etc. for different cameras
```

Or mount specific device:
```yaml
devices:
  - /dev/video2:/dev/video0  # Use /dev/video2, expose as /dev/video0
```

### Display Configuration

For hardware testing, ensure X11 access:

```bash
# Allow Docker to access X11
xhost +local:docker

# Or set DISPLAY explicitly
export DISPLAY=:0
docker compose up
```

**If display doesn't work**:
```bash
# Check if X11 socket is accessible
ls -la /tmp/.X11-unix/

# Try with explicit Display variable
docker compose -e DISPLAY=$DISPLAY up
```

### Network Configuration

The application uses a bridge network `dds_network` on `172.20.0.0/16`:

```yaml
networks:
  dds_network:
    ipam:
      config:
        - subnet: 172.20.0.0/16
```

To use a different subnet, edit `docker-compose.yml` or create an override:

```bash
docker compose -f docker-compose.yml -f docker-compose.override.yml up
```

## Monitoring & Debugging

### View Container Logs

```bash
# All containers
docker compose logs -f

# Specific container
docker compose logs -f publisher
docker compose logs -f subscriber

# Last 50 lines
docker compose logs --tail=50 publisher
```

### Check Container Status

```bash
docker compose ps

# See detailed status
docker compose ps --services
```

### Execute Commands in Container

```bash
# Get shell in publisher
docker exec -it camera_publisher_cpp bash

# List built binaries
docker exec camera_publisher_cpp ls -la /app/build/

# Check DDS configuration
docker exec camera_publisher_cpp cat /app/cyclonedds.xml
```

### Inspect Network

```bash
# Check container IPs
docker compose exec publisher hostname -I
docker compose exec subscriber hostname -I

# Test connectivity
docker compose exec subscriber ping publisher
```

## Performance Tuning

### DDS Configuration

Edit `/app/cyclonedds.xml` in the Dockerfiles to tune:
- UDP buffer sizes
- Network interface selection
- Domain ID configuration
- QoS policies

Example (in Dockerfile):
```dockerfile
RUN cat > /app/cyclonedds.xml << 'EOF'
<?xml version="1.0" encoding="UTF-8" ?>
<CycloneDDS xmlns="https://cdds.io/config">
    <Domain id="any">
        <General>
            <NetworkInterfaceAddress>auto</NetworkInterfaceAddress>
            <MaxMessageSize>65500</MaxMessageSize>
        </General>
    </Domain>
</CycloneDDS>
EOF
```

### Camera Performance

```bash
# In Dockerfile.publisher, add parameters:
CMD ["/app/build/camera_publisher", "--camera", "0", "--fps", "30", "--width", "640", "--height", "480"]
```

### Qt Performance

For subscriber display optimization:
```bash
docker compose exec subscriber env | grep QT
# Adjust QT settings as needed
```

## Troubleshooting

### Camera not found

```bash
# Check if camera exists on host
ls -la /dev/video*

# Check if device is passed correctly
docker compose exec publisher ls -la /dev/video*

# Try different camera index
docker compose exec publisher /app/build/camera_publisher --camera 1
```

### Display not showing

```bash
# Ensure DISPLAY is set
echo $DISPLAY

# Check X11 access
xhost +local:docker

# Verify socket mounted
docker compose exec subscriber ls -la /tmp/.X11-unix/
```

### Memory/CPU issues

```bash
# Limit resources in docker-compose.yml:
services:
  publisher:
    deploy:
      resources:
        limits:
          cpus: '1'
          memory: 512M
```

## Advanced Usage

### Custom Network

```bash
# Use host network for low-latency
services:
  publisher:
    network_mode: "host"
```

### Volume Mounting

For persistent data:
```yaml
volumes:
  dds_network_cache:
    driver: local

services:
  publisher:
    volumes:
      - dds_network_cache:/app/cache
```

### Multi-host Deployment

For systems on different hosts, configure DDS:
```bash
# Use environment variable to point to DDS daemon
docker compose -e CYCLONEDDS_URI=file:///app/cyclonedds-multihost.xml up
```

## Build in CI/CD Pipeline

### GitHub Actions Example

```yaml
- name: Build Docker images
  run: |
    docker build -f Dockerfile.cyclonedds-base -t cyclonedds-base:latest .
    docker build -f Dockerfile.publisher -t camera-publisher:latest .
    docker build -f Dockerfile.subscriber -t camera-subscriber:latest .

- name: Test with docker-compose
  run: |
    docker compose -f docker-compose.headless.yml up --abort-on-container-exit
```

## Summary

| Scenario | Command | Best For |
|----------|---------|----------|
| **Development with GUI** | `docker compose up` | Local hardware testing |
| **Production Server** | `docker compose -f docker-compose.headless.yml up -d` | Edge computing, no GUI |
| **CI/CD Pipeline** | Individual `docker build` commands | Faster rebuilds |
| **QML UI Testing** | `docker compose --profile qml up` | Advanced Qt/QML features |

For more details, see:
- [README.md](README.md) - Project overview
- [GETTING_STARTED.md](GETTING_STARTED.md) - Quick start guide
- [CMakeLists.txt](CMakeLists.txt) - Build configuration
- [docker-compose.yml](docker-compose.yml) - Hardware testing setup
