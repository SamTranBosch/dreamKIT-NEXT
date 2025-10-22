# Docker Deployment Guide

## Overview

This project includes Docker containers for both the camera publisher and subscriber, making it easy to deploy and test the camera streaming system in isolated environments.

## Quick Start

### 1. Build Images
```bash
./build.sh
```

This will build two Docker images:
- `camera-publisher:latest` - Captures and publishes camera frames
- `camera-subscriber:latest` - Receives and processes frames

### 2. Start Containers
```bash
# Start in background (default)
./start.sh

# Start in foreground (see logs directly)
./start.sh --foreground

# Use specific camera
./start.sh --camera 1 --camera-id front_camera
```

### 3. Monitor Logs
```bash
# View publisher logs
docker-compose logs -f publisher

# View subscriber logs
docker-compose logs -f subscriber

# View both
docker-compose logs -f
```

### 4. Stop Containers
```bash
# Stop containers (keep images)
./stop.sh

# Stop and remove volumes
./stop.sh --remove-volumes

# Stop and remove images
./stop.sh --remove-images

# Full cleanup
./stop.sh --clean
```

## Docker Images

### Publisher Image (`Dockerfile.publisher`)

**Base**: Python 3.9 slim
**Dependencies**: OpenCV, NumPy, Protobuf, ZeroMQ
**Exposed Port**: 5555
**Camera Access**: Requires `/dev/video0` device mapping

**Features**:
- Captures frames from camera device
- Encodes frames (JPEG/PNG/BGR8)
- Serializes with Protobuf
- Publishes via ZeroMQ

### Subscriber Image (`Dockerfile.subscriber`)

**Base**: Python 3.9 slim
**Dependencies**: OpenCV, NumPy, Protobuf, ZeroMQ
**No Display**: Runs in headless mode by default

**Features**:
- Receives frames via ZeroMQ
- Deserializes Protobuf messages
- Decodes frames
- Logs frame statistics

## Docker Compose Configuration

The `docker-compose.yml` file orchestrates both containers:

```yaml
services:
  publisher:
    - Maps camera device (/dev/video0)
    - Exposes port 5555
    - Configurable via environment variables

  subscriber:
    - Depends on publisher
    - Connects to publisher via internal network
    - Runs in headless mode
```

### Network Architecture

```
Host Machine
│
├─ /dev/video0 ────────────────┐
│                              │
│  Docker Bridge Network       │
│  (camera-net)                │
│                              ▼
│  ┌─────────────────────────────────┐
│  │  Publisher Container            │
│  │  - Reads from /dev/video0       │
│  │  - Encodes frames               │
│  │  - Publishes on port 5555       │
│  └────────────┬────────────────────┘
│               │ ZeroMQ (tcp://publisher:5555)
│               ▼
│  ┌─────────────────────────────────┐
│  │  Subscriber Container           │
│  │  - Connects to publisher:5555   │
│  │  - Receives and decodes frames  │
│  │  - Logs statistics              │
│  └─────────────────────────────────┘
│
└─ Host port 5555 (optional external access)
```

## Environment Variables

### Publisher
- `CAMERA_INDEX`: Camera device index (default: 0)
- `CAMERA_ID`: Camera identifier (default: camera_0)
- `PORT`: ZeroMQ port (default: 5555)
- `ENCODING`: Image encoding (JPEG/PNG/BGR8, default: JPEG)
- `QUALITY`: JPEG quality 1-100 (default: 85)

### Subscriber
- `PUBLISHER_HOST`: Publisher hostname (default: publisher)
- `PORT`: ZeroMQ port (default: 5555)
- `CAMERA_ID`: Camera identifier to subscribe (default: camera_0)
- `NO_DISPLAY`: Disable display (default: true)

### Custom Configuration

Create a `.env` file:
```bash
CAMERA_INDEX=0
CAMERA_ID=camera_0
PORT=5555
ENCODING=JPEG
QUALITY=90
```

Then start containers:
```bash
docker-compose up
```

## Scripts Reference

### build.sh
```bash
./build.sh
```
- Builds both Docker images
- Shows built images
- No arguments required

### start.sh
```bash
./start.sh [OPTIONS]

Options:
  -f, --foreground    Run in foreground (default: background)
  --camera INDEX      Camera device index (default: 0)
  --camera-id ID      Camera identifier (default: camera_0)
  -h, --help          Show help message
```

Examples:
```bash
# Background mode
./start.sh

# Foreground mode (see logs)
./start.sh --foreground

# Custom camera
./start.sh --camera 1 --camera-id front_camera
```

### stop.sh
```bash
./stop.sh [OPTIONS]

Options:
  -v, --remove-volumes  Remove volumes
  -i, --remove-images   Remove images
  -c, --clean           Remove volumes and images
  -h, --help            Show help message
```

Examples:
```bash
# Stop containers only
./stop.sh

# Stop and remove volumes
./stop.sh --remove-volumes

# Full cleanup
./stop.sh --clean
```

## Manual Docker Commands

### Build Images
```bash
# Publisher
docker build -t camera-publisher:latest -f Dockerfile.publisher .

# Subscriber
docker build -t camera-subscriber:latest -f Dockerfile.subscriber .

# Both with docker-compose
docker-compose build
```

### Run Containers
```bash
# Start both
docker-compose up -d

# Start specific container
docker-compose up -d publisher
docker-compose up -d subscriber
```

### View Logs
```bash
# Follow logs
docker-compose logs -f

# Last 100 lines
docker-compose logs --tail=100

# Specific container
docker-compose logs -f publisher
```

### Stop Containers
```bash
# Stop
docker-compose stop

# Stop and remove
docker-compose down

# Stop, remove, and clean volumes
docker-compose down -v
```

### Inspect Containers
```bash
# Container status
docker-compose ps

# Container details
docker inspect camera-publisher

# Resource usage
docker stats camera-publisher camera-subscriber
```

## Troubleshooting

### Camera Not Accessible
**Error**: `Could not open camera device 0`

**Solutions**:
1. Verify camera exists:
   ```bash
   ls -l /dev/video*
   ```

2. Check device permissions:
   ```bash
   sudo chmod 666 /dev/video0
   ```

3. Add user to video group:
   ```bash
   sudo usermod -aG video $USER
   ```

4. Use privileged mode in docker-compose.yml:
   ```yaml
   privileged: true
   ```

### Subscriber Not Receiving Frames
**Error**: `Received 0 frames`

**Solutions**:
1. Check publisher is running:
   ```bash
   docker-compose logs publisher
   ```

2. Verify network connectivity:
   ```bash
   docker exec camera-subscriber ping publisher
   ```

3. Check port binding:
   ```bash
   docker port camera-publisher 5555
   ```

4. Ensure subscriber started after publisher:
   ```bash
   docker-compose restart subscriber
   ```

### Build Failures
**Error**: Package installation fails

**Solutions**:
1. Update package lists:
   ```dockerfile
   RUN apt-get update && apt-get upgrade -y
   ```

2. Use specific package versions:
   ```dockerfile
   RUN pip install opencv-python==4.8.0.74
   ```

3. Increase build timeout:
   ```bash
   DOCKER_BUILDKIT=1 docker-compose build --no-cache
   ```

### Permission Denied on Scripts
**Error**: `Permission denied: ./build.sh`

**Solution**:
```bash
chmod +x build.sh start.sh stop.sh
```

## Performance Considerations

### Resource Limits
Add to docker-compose.yml:
```yaml
services:
  publisher:
    deploy:
      resources:
        limits:
          cpus: '1.0'
          memory: 512M
        reservations:
          cpus: '0.5'
          memory: 256M
```

### Multi-Camera Setup
Run multiple publisher instances:
```bash
# Terminal 1: Camera 0
docker run -d --name pub0 --device=/dev/video0 \
  -e CAMERA_INDEX=0 -e CAMERA_ID=cam0 -e PORT=5555 \
  camera-publisher:latest

# Terminal 2: Camera 1
docker run -d --name pub1 --device=/dev/video1 \
  -e CAMERA_INDEX=1 -e CAMERA_ID=cam1 -e PORT=5556 \
  camera-publisher:latest
```

### Network Performance
For better performance, use host networking:
```yaml
services:
  publisher:
    network_mode: "host"
```

## Production Deployment

### Health Checks
Add to docker-compose.yml:
```yaml
services:
  publisher:
    healthcheck:
      test: ["CMD", "python3", "-c", "import zmq; zmq.Context()"]
      interval: 30s
      timeout: 10s
      retries: 3
```

### Restart Policies
```yaml
services:
  publisher:
    restart: always  # or unless-stopped
```

### Logging
```yaml
services:
  publisher:
    logging:
      driver: "json-file"
      options:
        max-size: "10m"
        max-file: "3"
```

## Integration Examples

### With Kubernetes
```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: camera-publisher
spec:
  replicas: 1
  template:
    spec:
      containers:
      - name: publisher
        image: camera-publisher:latest
        securityContext:
          privileged: true
        volumeMounts:
        - name: dev-video
          mountPath: /dev/video0
      volumes:
      - name: dev-video
        hostPath:
          path: /dev/video0
```

### With Docker Swarm
```bash
docker stack deploy -c docker-compose.yml camera-streaming
```

## Summary

The Docker setup provides:
- Isolated, reproducible environments
- Easy deployment and scaling
- Simplified dependency management
- Network isolation and security
- Resource management and monitoring

Use `./build.sh`, `./start.sh`, and `./stop.sh` for quick operations.
