# Docker Quick Start

## TL;DR
```bash
# Build images (first time only, takes ~5-10 minutes)
./build.sh

# Start containers in background
./start.sh

# View logs
docker compose logs -f

# Stop containers
./stop.sh
```

## What Gets Created

Two Docker containers:
1. **camera-publisher** - Captures camera frames and publishes via ZeroMQ
2. **camera-subscriber** - Receives and processes frames

## Directory Structure

```
camera_streaming/
├── Dockerfile.publisher      # Publisher container definition
├── Dockerfile.subscriber     # Subscriber container definition
├── docker-compose.yml        # Container orchestration
├── build.sh                  # Build images script
├── start.sh                  # Start containers script
├── stop.sh                   # Stop containers script
└── DOCKER.md                 # Detailed documentation
```

## Common Commands

### Build
```bash
./build.sh                    # Build both images
```

### Start
```bash
./start.sh                    # Background mode
./start.sh --foreground       # Foreground mode (see logs)
./start.sh --camera 1         # Use different camera
```

### Monitor
```bash
docker compose logs -f        # Follow all logs
docker compose logs -f publisher    # Publisher only
docker compose logs -f subscriber   # Subscriber only
docker compose ps             # Container status
```

### Stop
```bash
./stop.sh                     # Stop containers
./stop.sh --clean             # Stop and remove everything
```

## Expected Output

### Publisher Logs
```
Opening camera device 0...
Camera opened: 640x480 @ 30 FPS
ZeroMQ publisher ready on tcp://*:5555

Published 48 frames | FPS: 30.0 | Size: 49.6 KB
Published 78 frames | FPS: 30.0 | Size: 50.0 KB
```

### Subscriber Logs
```
ZeroMQ subscriber connected to tcp://publisher:5555
Subscribed to topic: camera_0

Received 44 frames | FPS: 30.0
Received 75 frames | FPS: 30.0
```

## Troubleshooting

### Camera not accessible
```bash
# Check camera device
ls -l /dev/video*

# Fix permissions
sudo chmod 666 /dev/video0
```

### No frames received
```bash
# Restart subscriber
docker compose restart subscriber

# Check network
docker exec camera-subscriber ping publisher
```

### Build errors
```bash
# Clean build
docker compose build --no-cache
```

## Configuration

Edit `docker-compose.yml` environment variables:
```yaml
environment:
  - CAMERA_INDEX=0        # Camera device number
  - CAMERA_ID=camera_0    # Camera identifier
  - ENCODING=JPEG         # JPEG, PNG, or BGR8
  - QUALITY=85            # JPEG quality (1-100)
```

## Performance

- **Resolution**: 640x480
- **FPS**: 30
- **Frame Size**: ~50KB (JPEG quality 85)
- **Latency**: <50ms
- **Bandwidth**: ~12 Mbps

## Next Steps

- Read [DOCKER.md](DOCKER.md) for detailed documentation
- Read [ARCHITECTURE.md](ARCHITECTURE.md) for system design
- Read [README.md](README.md) for full project documentation
