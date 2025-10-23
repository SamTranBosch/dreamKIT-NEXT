# Quick Start - Hardware Testing

Get the camera streaming application running with real hardware in 5 minutes.

## Prerequisites

- Docker and Docker Compose installed
- Camera device connected (USB or built-in)
- X11 display server (for GUI; optional)

## Option 1: With X11 Display (Recommended for Development)

```bash
# 1. Enable X11 access for Docker
xhost +local:docker

# 2. Build and run
docker compose up

# 3. You should see a window with camera stream
```

**Troubleshooting**:
```bash
# Check your DISPLAY
echo $DISPLAY  # Should be something like :0 or :1

# If nothing appears, check logs
docker compose logs subscriber

# Verify X11 socket
ls -la /tmp/.X11-unix/
```

## Option 2: Headless Mode (For Servers)

```bash
# Run without GUI
docker compose -f docker-compose.headless.yml up

# Check logs
docker compose -f docker-compose.headless.yml logs -f publisher
docker compose -f docker-compose.headless.yml logs -f subscriber
```

## Option 3: With QML UI

```bash
# Run with advanced Qt/QML interface
docker compose --profile qml up
```

## Common Issues

### "Can't open camera"

```bash
# Check if camera exists
ls -la /dev/video*

# If not, connect USB camera and check again
# Try different camera index
# Edit docker-compose.yml:
#   environment:
#     - CAMERA_INDEX=1
```

### Display not showing

```bash
# Make sure DISPLAY is set
export DISPLAY=:0
docker compose up

# Or allow all local X connections
xhost +local:
```

### Network issues

```bash
# Verify containers can see each other
docker compose exec subscriber ping publisher
# Should get responses

# Check logs for DDS errors
docker compose logs | grep -i dds
```

## Configuration

### Change Camera

Edit `docker-compose.yml`:
```yaml
environment:
  - CAMERA_INDEX=0  # Change to 1, 2, etc.
```

### Adjust Display

```bash
# If using multiple displays
export DISPLAY=:1
docker compose up
```

### Run in Background

```bash
docker compose up -d
docker compose logs -f  # View logs
docker compose down     # Stop containers
```

## What's Running?

- **Publisher**: Reads from camera, sends frames via DDS
- **Subscriber**: Receives frames, displays in window (or logs if headless)
- **Network**: Both connected via `dds_network` bridge

## Next Steps

See [DEPLOYMENT.md](DEPLOYMENT.md) for advanced configuration and troubleshooting.

## Testing the Pipeline

```bash
# View publisher logs
docker compose logs publisher

# View subscriber logs
docker compose logs subscriber

# Execute commands in running container
docker compose exec publisher ls -la /app/build/

# Interactive shell
docker compose exec subscriber /bin/bash
```

## Cleanup

```bash
# Stop containers
docker compose down

# Remove images
docker image rm camera_streaming_cpp-publisher camera_streaming_cpp-subscriber

# Clean everything
docker system prune -a
```

## Performance Notes

- Frame rate limited by camera capabilities
- Default resolution: varies by camera
- Network latency: minimal (same host bridge network)
- CPU usage: ~10-20% per process on modern hardware

Enjoy the camera streaming! 📷
