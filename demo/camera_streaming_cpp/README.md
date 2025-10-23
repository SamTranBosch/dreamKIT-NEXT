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

## Running with Docker Compose

### Quick Start - Using Helper Scripts

The easiest way to start/stop containers with different modes:

```bash
# Start with default mode (real camera + X11 GUI)
./start.sh

# Start test mode (video file + X11 GUI)
./start.sh test

# Start headless mode (no X11 display)
./start.sh headless

# Stop containers
./stop.sh
```

### Advanced - Direct Docker Compose Commands

For test with video file:
```bash
docker compose -f docker-compose.test.yml build
docker compose -f docker-compose.test.yml up
```

For real camera hardware:
```bash
docker compose build
docker compose up
```

For headless/server mode:
```bash
docker compose -f docker-compose.headless.yml build
docker compose -f docker-compose.headless.yml up
```

### Stop Containers

Using helper script:
```bash
./stop.sh
```

Or directly:
```bash
docker compose down
# or for specific config:
docker compose -f docker-compose.test.yml down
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

## Documentation

### Getting Started
- **[QUICK_START_TEST.md](QUICK_START_TEST.md)** - Quick reference for testing with video files
- **[QUICK_START_HARDWARE.md](QUICK_START_HARDWARE.md)** - Quick reference for real camera hardware

### Deployment
- **[DEPLOYMENT.md](DEPLOYMENT.md)** - Docker Compose deployment guide
- **[K3S.md](K3S.md)** - K3s Kubernetes deployment guide
- **[TESTING_GUIDE.md](TESTING_GUIDE.md)** - Comprehensive testing procedures

### Reference
- **[HARDWARE_TESTING.md](HARDWARE_TESTING.md)** - Hardware-specific testing procedures
- **[TEST_RESULTS.md](TEST_RESULTS.md)** - Detailed test verification results
- **[FIXES_APPLIED.md](FIXES_APPLIED.md)** - Technical details of fixes and improvements

## Troubleshooting

### Camera Not Found

**Problem:** Publisher shows "Error: Could not open camera 0"

**Solution:**
- This is expected on VirtualBox (no hardware camera)
- Use test video file mode: `docker compose -f docker-compose.test.yml up`
- For real hardware, ensure `/dev/video0` is available: `ls -l /dev/video*`

### GUI Window Not Appearing

**Problem:** No window visible on X11 display

**Solution:**
- Verify X11 display is available: `echo $DISPLAY`
- Check X11 socket is mounted: `ls -la /tmp/.X11-unix`
- Ensure .Xauthority permissions: `xhost +local:docker`

### DDS Connection Issues

**Problem:** Publisher and subscriber not communicating

**Solution:**
- Check Docker network: `docker network ls`
- Verify containers are on same network: `docker inspect <container_id>`
- Check DDS configuration in logs: `docker logs camera_publisher_cpp | grep DDS`

## Performance

- Default resolution: 640x480
- Target frame rate: ~30 FPS
- The system automatically adjusts based on network and processing capabilities

## License

This project is provided as-is for educational and development purposes.
