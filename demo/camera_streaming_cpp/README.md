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

### Build and Run

```bash
docker-compose build
docker-compose up
```

### Build Without Cache

```bash
docker-compose build --no-cache
docker-compose up
```

### Stop

```bash
docker-compose down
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
