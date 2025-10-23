# Docker Build Guide - C++ DDS Camera Streaming

This guide provides comprehensive instructions for building and running the C++ DDS camera streaming system using Docker.

## Overview

The project uses a multi-stage Docker build process:

1. **Base Image** (`cyclonedds-base:latest`): Contains all dependencies
   - Ubuntu 22.04
   - CycloneDDS (C library + C++ bindings)
   - OpenCV 4.x
   - Qt5 (Core, Gui, Widgets, Qml, Quick)
   - IDL compiler (idlc)
   - Build tools (CMake, GCC)

2. **Publisher Image** (`camera-publisher:latest`): Builds on base image
   - Copies publisher source code
   - Compiles camera_publisher executable
   - Includes DDS configuration

3. **Subscriber Image** (`camera-subscriber:latest`): Builds on base image
   - Copies subscriber source code
   - Compiles camera_subscriber executable
   - Includes DDS configuration

## Build Scripts

### 1. build_docker.sh (Advanced Control)

Comprehensive build script with full control over the build process.

#### Features
- Build individual components or all at once
- Dependency checking
- Error handling
- Colored output
- Dry-run mode for testing
- Docker registry push support
- Skip base image rebuild option
- No-cache building

#### Usage

```bash
chmod +x build_docker.sh

# Build everything
./build_docker.sh

# Build with options
./build_docker.sh [OPTIONS]
```

#### Options

```
-h, --help              Show help message
-a, --all               Build all images (default)
-b, --base              Build only base image
-p, --publisher         Build only publisher image
-s, --subscriber        Build only subscriber image
--skip-base             Skip base image rebuild (use existing)
--push                  Push images to registry after build
--registry REGISTRY     Docker registry URL (e.g., docker.io/username)
--no-cache              Build without using cache
--dry-run               Show what would be built without building
```

#### Examples

```bash
# Build all images (default)
./build_docker.sh

# Build individual components
./build_docker.sh --base
./build_docker.sh --publisher
./build_docker.sh --subscriber

# Rebuild only publisher and subscriber (skip base)
./build_docker.sh --skip-base -p -s

# Build without cache
./build_docker.sh --no-cache

# Test build process without actually building
./build_docker.sh --dry-run

# Build and push to registry
./build_docker.sh --registry docker.io/myusername --push

# Combine options
./build_docker.sh --skip-base -p --no-cache
```

#### Build Process

The script performs the following steps:

1. **Dependency Check**: Verifies Docker is installed and running, checks for required files
2. **Base Image Build**: Creates cyclonedds-base:latest (~15-20 minutes first time)
3. **Publisher Build**: Builds camera-publisher:latest on base image (~5-10 minutes)
4. **Subscriber Build**: Builds camera-subscriber:latest on base image (~5-10 minutes)
5. **Push (Optional)**: Pushes images to specified registry
6. **Summary**: Shows build results and next steps

### 2. docker_compose_helper.sh (Easy Operations)

Simple helper script for common Docker Compose operations.

#### Features
- Service management (up, down, restart)
- Logging (follow logs, view specific services)
- Service status checking
- Automated testing
- Interactive shell access
- Cleanup utilities

#### Usage

```bash
chmod +x docker_compose_helper.sh

./docker_compose_helper.sh [COMMAND] [OPTIONS]
```

#### Commands

```
build               Build all images
build-base          Build base image only
up                  Start all services
down                Stop all services
logs                Show logs from all services
logs-pub            Show publisher logs
logs-sub            Show subscriber logs
status              Show service status
test                Build and run tests (10 seconds)
clean               Stop and remove all containers
restart             Restart all services
bash-pub            Open bash in publisher container
bash-sub            Open bash in subscriber container
```

#### Log Options

```
-f, --follow        Follow log output
-n NUM              Show last NUM lines
```

#### Examples

```bash
# Build and start
./docker_compose_helper.sh build
./docker_compose_helper.sh up

# Monitor services
./docker_compose_helper.sh status
./docker_compose_helper.sh logs -f

# View specific service logs
./docker_compose_helper.sh logs-pub -f
./docker_compose_helper.sh logs-sub -n 50

# Interactive access
./docker_compose_helper.sh bash-pub
./docker_compose_helper.sh bash-sub

# Run automated test
./docker_compose_helper.sh test

# Cleanup
./docker_compose_helper.sh down
./docker_compose_helper.sh clean
```

## Quick Start

### Option 1: Using Helper Script (Recommended)

```bash
# Make scripts executable
chmod +x docker_compose_helper.sh

# Build images
./docker_compose_helper.sh build

# Start services
./docker_compose_helper.sh up

# Monitor logs in another terminal
./docker_compose_helper.sh logs -f

# Stop when done
./docker_compose_helper.sh down
```

### Option 2: Using Full Build Script

```bash
# Make script executable
chmod +x build_docker.sh

# Build all images
./build_docker.sh

# Start with docker-compose
docker compose up

# Stop when done
docker compose down
```

### Option 3: Manual Docker Commands

```bash
# Build images
docker compose build

# Start services
docker compose up

# View logs
docker compose logs -f

# Stop services
docker compose down
```

## Build Time Estimates

- **First Build (Full)**
  - Base image: 15-20 minutes
  - Publisher: 2-3 minutes
  - Subscriber: 2-3 minutes
  - **Total: ~20-25 minutes**

- **Subsequent Builds (Apps Only)**
  - Publisher: 2-3 minutes
  - Subscriber: 2-3 minutes
  - **Total: ~5-7 minutes**

- **Rebuilds with Cache**
  - All images: 1-2 minutes

## Troubleshooting

### Build Fails: "cyclonedds-base:latest not found"

**Cause**: Base image hasn't been built yet.

**Solution**:
```bash
./build_docker.sh --base
```

### Build Fails: "Docker daemon is not running"

**Cause**: Docker service is not started.

**Solution**:
```bash
# Linux (systemd)
sudo systemctl start docker

# Or restart Docker service for your OS
```

### Build is Very Slow or Gets Stuck

**Cause**: Network issues or resource constraints.

**Solution**:
```bash
# Use --no-cache to rebuild from scratch
./build_docker.sh --no-cache

# Or rebuild base image
./build_docker.sh --base --no-cache
```

### Containers Don't Communicate via DDS

**Check**:
1. Both containers are on the same network:
   ```bash
   docker network ls
   docker network inspect <network_name>
   ```

2. Check container logs for DDS errors:
   ```bash
   docker compose logs publisher
   docker compose logs subscriber
   ```

3. Verify DDS configuration:
   ```bash
   docker compose exec publisher cat /app/cyclonedds.xml
   ```

### Camera Not Found in Publisher

**Check**:
1. Camera device exists on host:
   ```bash
   ls -la /dev/video*
   ```

2. Camera permissions:
   ```bash
   sudo usermod -a -G video $(whoami)
   ```

3. Docker device mapping in docker-compose.yml:
   ```yaml
   devices:
     - /dev/video0:/dev/video0
   ```

## Advanced Usage

### Building Multiple Versions

```bash
# Build different versions for different registry namespaces
./build_docker.sh --registry docker.io/myuser --push
./build_docker.sh --registry myregistry.azurecr.io --push
```

### Rebuilding Only Publisher

```bash
# Skip base image, rebuild only publisher
./build_docker.sh --skip-base --publisher
```

### Development Workflow

```bash
# Initial setup
./build_docker.sh

# During development - rebuild apps without base image
./build_docker.sh --skip-base -p -s

# Force rebuild without cache
./build_docker.sh --skip-base --no-cache -p -s

# Test
./docker_compose_helper.sh test
```

### Automated Testing

```bash
# Run quick 10-second test with automatic cleanup
./docker_compose_helper.sh test

# Or run with full build output
./build_docker.sh --dry-run  # Preview what would happen
./build_docker.sh             # Build everything
docker compose up -d          # Start services
sleep 10                      # Run for 10 seconds
docker compose down           # Stop and cleanup
```

## Docker Image Details

### Base Image Size
- ~1-2 GB (uncompressed)
- Contains all dependencies for both publisher and subscriber

### Publisher Image Size
- ~1-1.5 GB (inherits from base)
- Minimal application-specific files

### Subscriber Image Size
- ~1-1.5 GB (inherits from base)
- Minimal application-specific files

## Performance Tuning

### For Faster Builds

1. **Use BuildKit** (Docker 18.09+):
   ```bash
   DOCKER_BUILDKIT=1 ./build_docker.sh
   ```

2. **Use build cache**:
   ```bash
   # Subsequent builds will use cache automatically
   ./build_docker.sh
   ```

3. **Skip base rebuild**:
   ```bash
   ./build_docker.sh --skip-base -p -s
   ```

### For Smaller Images

1. **Use multi-stage build** (already implemented)
2. **Share base image** between publisher and subscriber
3. **Remove build tools from final image** (if needed)

## Environment Variables

### Build-time

- `DOCKER_BUILDKIT=1`: Enable Docker BuildKit for faster builds

### Runtime

- `CYCLONEDDS_URI`: Path to DDS configuration (default: `file:///app/cyclonedds.xml`)
- `QT_QPA_PLATFORM`: Qt platform plugin (set to `offscreen` for headless)
- `CAMERA_ID`: Camera device ID for publisher (default: 0)

## Docker Network

The project uses a bridge network for communication:

```yaml
networks:
  dds_network:
    driver: bridge
```

Both publisher and subscriber connect to this network, allowing DDS auto-discovery.

## CI/CD Integration

### GitHub Actions Example

```yaml
name: Build Docker Images

on: [push, pull_request]

jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v2
      - name: Build images
        run: ./build_docker.sh
      - name: Run tests
        run: ./docker_compose_helper.sh test
```

## Security Considerations

1. **Privileged Mode**: Publisher uses `privileged: true` for camera access
   - Limit to trusted hosts only
   - Consider using device mapping instead

2. **Network Isolation**: DDS network is isolated from host
   - Add firewall rules if exposing ports

3. **Image Scanning**: Scan images for vulnerabilities:
   ```bash
   docker scan camera-publisher:latest
   docker scan camera-subscriber:latest
   ```

## Additional Resources

- [CycloneDDS Documentation](https://cyclonedds.io/)
- [Docker Documentation](https://docs.docker.com/)
- [Docker Compose Documentation](https://docs.docker.com/compose/)
- [OpenCV Documentation](https://docs.opencv.org/)
- [Qt Documentation](https://doc.qt.io/)

## Support

For issues or questions:
1. Check logs: `docker compose logs`
2. Verify dependencies: `./build_docker.sh --dry-run`
3. Test with helper: `./docker_compose_helper.sh test`
4. Review error messages carefully
