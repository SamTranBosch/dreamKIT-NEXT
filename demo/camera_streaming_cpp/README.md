# Camera Streaming with C++ and DDS

This project implements camera streaming using C++ with DDS (Data Distribution Service) middleware. The publisher captures camera frames using OpenCV and publishes them via CycloneDDS, while the subscriber receives frames and displays them using Qt and OpenCV.

## Architecture

- **Publisher**: C++ application using OpenCV for camera capture and CycloneDDS for publishing
- **Subscriber**: Qt-based C++ application using CycloneDDS and OpenCV for receiving and displaying frames
- **Communication**: CycloneDDS (Eclipse Cyclone DDS)
- **Message Format**: IDL-defined CameraImage structure

## Project Structure

```
camera_streaming_cpp/
├── idl/
│   └── CameraImage.idl          # DDS message definition
├── publisher/
│   └── camera_publisher.cpp     # Publisher implementation
├── subscriber/
│   └── camera_subscriber.cpp    # Qt-based subscriber implementation
├── build/                       # Build directory
├── CMakeLists.txt              # CMake build configuration
├── Dockerfile.publisher        # Publisher Docker image
├── Dockerfile.subscriber       # Subscriber Docker image
├── docker-compose.yml          # Docker Compose configuration
├── build.sh                    # Local build script
└── README.md                   # This file
```

## Dependencies

- CMake 3.16+
- C++17 compiler
- OpenCV 4.x
- CycloneDDS
- CycloneDDS C++ bindings
- Qt5 (Core, Gui, Widgets)

## Building Locally

### Prerequisites

Install dependencies on Ubuntu:

```bash
sudo apt-get update
sudo apt-get install -y \
    build-essential cmake git wget \
    libopencv-dev \
    qt5-qmake qtbase5-dev
```

### Install CycloneDDS

```bash
# Install CycloneDDS
git clone https://github.com/eclipse-cyclonedds/cyclonedds.git
cd cyclonedds && mkdir build && cd build
cmake -DCMAKE_INSTALL_PREFIX=/usr/local ..
sudo cmake --build . --target install

# Install CycloneDDS C++ bindings
cd ../..
git clone https://github.com/eclipse-cyclonedds/cyclonedds-cxx.git
cd cyclonedds-cxx && mkdir build && cd build
cmake -DCMAKE_INSTALL_PREFIX=/usr/local ..
sudo cmake --build . --target install
```

### Build the Project

```bash
chmod +x build.sh
./build.sh
```

Or manually:

```bash
mkdir -p build
cd build
cmake ..
make
```

## Running Locally

### Terminal 1 - Publisher

```bash
./build/camera_publisher --camera 0
```

Options:
- `--camera <id>`: Camera device ID (default: 0)
- `--duration <seconds>`: Run for specified seconds (default: indefinite)

### Terminal 2 - Subscriber

```bash
./build/camera_subscriber
```

Options:
- `--duration <seconds>`: Run for specified seconds (default: indefinite)
- `--no-display`: Run without GUI display

## Running with Docker

### Quick Start (Recommended)

Use the helper script for convenient Docker operations:

```bash
chmod +x docker_compose_helper.sh
./docker_compose_helper.sh build      # Build all images
./docker_compose_helper.sh up         # Start services
./docker_compose_helper.sh logs -f    # Follow logs
./docker_compose_helper.sh down       # Stop services
```

### Advanced Docker Build Script

For more control over the build process, use the comprehensive build script:

```bash
chmod +x build_docker.sh

# Build all images
./build_docker.sh

# Build specific images
./build_docker.sh --base              # Build only base image
./build_docker.sh --publisher         # Build only publisher
./build_docker.sh --subscriber        # Build only subscriber

# Build without cache
./build_docker.sh --no-cache

# Skip base image rebuild
./build_docker.sh --skip-base -p -s   # Rebuild apps only

# Dry run (show what would be built)
./build_docker.sh --dry-run

# Push to registry
./build_docker.sh --registry myregistry --push
```

### Manual Docker Build

```bash
# Build and run
docker compose build
docker compose up

# Build without cache
docker compose build --no-cache
docker compose up

# Stop
docker compose down
```

### Docker Compose Helper Commands

```bash
# Build images
./docker_compose_helper.sh build           # Build all images
./docker_compose_helper.sh build-base      # Build base image only

# Service management
./docker_compose_helper.sh up              # Start all services
./docker_compose_helper.sh down            # Stop all services
./docker_compose_helper.sh restart         # Restart services

# Logging
./docker_compose_helper.sh logs            # Show all logs
./docker_compose_helper.sh logs -f         # Follow logs
./docker_compose_helper.sh logs-pub        # Publisher logs only
./docker_compose_helper.sh logs-sub        # Subscriber logs only

# Diagnostics
./docker_compose_helper.sh status          # Show service status
./docker_compose_helper.sh test            # Run automated test (10 seconds)

# Interactive access
./docker_compose_helper.sh bash-pub        # Open publisher shell
./docker_compose_helper.sh bash-sub        # Open subscriber shell

# Cleanup
./docker_compose_helper.sh clean           # Remove all containers and images
```

## DDS Configuration

The project uses CycloneDDS with auto-discovery on the local network. The configuration is stored in `cyclonedds.xml` and automatically created in Docker containers.

For custom DDS configuration, modify the CYCLONEDDS_URI environment variable or update the cyclonedds.xml file.

## Message Format

The CameraImage IDL definition:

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

## Troubleshooting

### Camera Access Issues

If the camera cannot be accessed in Docker:
- Ensure the device is passed correctly: `--device /dev/video0:/dev/video0`
- Use `privileged: true` in docker-compose.yml
- Check camera permissions: `ls -l /dev/video*`

### DDS Communication Issues

- Ensure both publisher and subscriber are on the same network
- Check firewall settings
- Verify CYCLONEDDS_URI is set correctly
- Use multicast if available, or configure unicast discovery

### Qt Display Issues

For headless environments, use `--no-display` flag or set:
```bash
export QT_QPA_PLATFORM=offscreen
```

## Performance

- Default resolution: 640x480
- Target frame rate: ~30 FPS
- The system automatically adjusts based on network and processing capabilities

## License

This project is provided as-is for educational and development purposes.
