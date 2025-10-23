# Camera Streaming Application - Deployment Guide

This guide explains how to deploy the camera streaming application using Docker Compose or Kubernetes (K3s).

## Quick Start

### Using Helper Scripts (Easiest)

```bash
# Start with default configuration
./start.sh

# Start in test mode (video file)
./start.sh test

# Start in headless mode (server)
./start.sh headless

# Stop services
./stop.sh
```

See `./start.sh --help` for all options.

## Deployment Overview

The application supports:
- **Docker Compose**: Local development and testing
- **Kubernetes (K3s)**: Production edge computing and multi-host deployments
- **Separate builds**: Publisher and Subscriber can be built independently
- **Multiple modes**: Default (camera), Test (video file), Headless (no display)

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

## Docker Compose Deployment

### Using Helper Scripts (Recommended)

The easiest way to manage different deployment modes:

```bash
# Real camera with X11 display
./start.sh default

# Test with synthetic video file
./start.sh test

# Headless mode (no display)
./start.sh headless

# View logs while running
./start.sh test --follow

# Stop services
./stop.sh all
```

For full options, see `./start.sh --help` and `./stop.sh --help`.

### Direct Docker Compose Commands

For testing scenarios:
```bash
# Test mode with video file
docker compose -f docker-compose.test.yml up

# Default mode (real camera)
docker compose up

# Headless mode
docker compose -f docker-compose.headless.yml up
```

### Deployment Modes

| Mode | Command | Use Case |
|------|---------|----------|
| **Default** | `./start.sh` | Local camera + X11 GUI |
| **Test** | `./start.sh test` | Synthetic video file (VirtualBox) |
| **Headless** | `./start.sh headless` | Server/embedded (no display) |
| **QML** | `./start.sh qml` | Advanced Qt/QML UI |

## Kubernetes (K3s) Deployment

For production edge computing and multi-node deployments, use K3s:

```bash
# Deploy all components
./k3s-deploy.sh all apply

# Deploy only publisher
./k3s-deploy.sh publisher apply

# Check deployment status
./k3s-deploy.sh all status

# View logs
./k3s-deploy.sh all logs

# Stop deployment
./k3s-deploy.sh all delete
```

**Key Benefits**:
- Multi-node deployment support
- Automated service discovery via DDS
- Resource limits and monitoring
- Easy scaling and rolling updates
- Health checks and automatic restarts

See **[K3S.md](K3S.md)** for comprehensive K3s deployment guide.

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
| **Quick Start** | `./start.sh` | Local development (default) |
| **Testing** | `./start.sh test` | VirtualBox with synthetic video |
| **Server/Headless** | `./start.sh headless` | Production without GUI |
| **K3s Edge** | `./k3s-deploy.sh all apply` | Multi-node edge computing |
| **Direct Docker Compose** | `docker compose up` | Custom configurations |

## Helper Scripts

- **start.sh** - Start containers with different modes (default, test, headless, qml)
- **stop.sh** - Stop containers for any mode
- **k3s-deploy.sh** - Deploy to K3s cluster (apply, delete, status, logs)

For more details, see:
- [README.md](README.md) - Project overview
- [K3S.md](K3S.md) - K3s deployment guide
- [TESTING_GUIDE.md](TESTING_GUIDE.md) - Testing procedures
- [CMakeLists.txt](CMakeLists.txt) - Build configuration
