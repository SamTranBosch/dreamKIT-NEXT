# CMake Build Options Reference

This document describes all available CMake build options for the camera streaming application.

## Build Target Options

### BUILD_PUBLISHER
- **Default**: `ON`
- **Type**: `BOOL`
- **Description**: Build the camera publisher application
- **Dependencies**: OpenCV, CycloneDDS
- **Use**: `cmake -DBUILD_PUBLISHER=ON ..`
- **Note**: Minimal footprint, only needs OpenCV for camera access

### BUILD_SUBSCRIBER
- **Default**: `ON`
- **Type**: `BOOL`
- **Description**: Build the basic subscriber with Qt5 GUI
- **Dependencies**: Qt5 (Core, Gui, Widgets), OpenCV, CycloneDDS
- **Use**: `cmake -DBUILD_SUBSCRIBER=ON ..`
- **Note**: Includes GUI window for displaying camera feed

### BUILD_SUBSCRIBER_QML
- **Default**: `OFF`
- **Type**: `BOOL`
- **Description**: Build the advanced QML-based subscriber
- **Dependencies**: Qt5 (Core, Gui, Qml, Quick), OpenCV, CycloneDDS
- **Use**: `cmake -DBUILD_SUBSCRIBER_QML=ON ..`
- **Note**: Advanced UI with QML, suitable for modern displays

## Common Build Configurations

### 1. Publisher Only (Minimal)
```bash
mkdir build && cd build
cmake -DBUILD_PUBLISHER=ON -DBUILD_SUBSCRIBER=OFF -DBUILD_SUBSCRIBER_QML=OFF ..
make camera_publisher
```
**Result**: Single small executable, no Qt5 required

### 2. Publisher + Basic Subscriber
```bash
mkdir build && cd build
cmake -DBUILD_PUBLISHER=ON -DBUILD_SUBSCRIBER=ON -DBUILD_SUBSCRIBER_QML=OFF ..
make
```
**Result**: Two executables, camera + GUI display

### 3. All Targets
```bash
mkdir build && cd build
cmake -DBUILD_PUBLISHER=ON -DBUILD_SUBSCRIBER=ON -DBUILD_SUBSCRIBER_QML=ON ..
make
```
**Result**: All three executables, full functionality

### 4. Subscriber Only
```bash
mkdir build && cd build
cmake -DBUILD_PUBLISHER=OFF -DBUILD_SUBSCRIBER=ON -DBUILD_SUBSCRIBER_QML=OFF ..
make camera_subscriber
```
**Result**: Subscriber only (useful for testing with external publishers)

## Docker Usage

### Build Publisher Docker Image
```dockerfile
RUN mkdir -p build && cd build && \
    cmake -DBUILD_PUBLISHER=ON -DBUILD_SUBSCRIBER=OFF -DBUILD_SUBSCRIBER_QML=OFF .. && \
    make camera_publisher
```

### Build Subscriber Docker Image
```dockerfile
RUN mkdir -p build && cd build && \
    cmake -DBUILD_PUBLISHER=OFF -DBUILD_SUBSCRIBER=ON -DBUILD_SUBSCRIBER_QML=OFF .. && \
    make camera_subscriber
```

### Build QML Subscriber Docker Image
```dockerfile
RUN mkdir -p build && cd build && \
    cmake -DBUILD_PUBLISHER=OFF -DBUILD_SUBSCRIBER=OFF -DBUILD_SUBSCRIBER_QML=ON .. && \
    make camera_subscriber_qml
```

## Docker Compose Integration

The `docker-compose.yml` uses these options automatically:

### docker-compose.yml (Hardware Testing)
- **Publisher**: Uses `Dockerfile.publisher` with `BUILD_PUBLISHER=ON`
- **Subscriber**: Uses `Dockerfile.subscriber` with `BUILD_SUBSCRIBER=ON`
- **Subscriber QML**: Uses `Dockerfile.subscriber.qml` with `BUILD_SUBSCRIBER_QML=ON` (profile: `qml`)

### docker-compose.headless.yml (Server)
- **Publisher**: Same as above
- **Subscriber**: Same as above (runs without display)

## Build Optimization Tips

### Reduce Image Size
```bash
# Build only what you need
cmake -DBUILD_PUBLISHER=ON -DBUILD_SUBSCRIBER=OFF -DBUILD_SUBSCRIBER_QML=OFF ..
```

### Faster Rebuilds
```bash
# Only rebuild specific target
make camera_publisher  # Don't rebuild subscriber
```

### Parallel Compilation
```bash
make -j$(nproc)  # Use all CPU cores
```

## Troubleshooting

### Qt5 not found
- **Issue**: `find_package(Qt5 REQUIRED ...) not found`
- **Solution**:
  ```bash
  # Set Qt5 path if not in default location
  cmake -DCMAKE_PREFIX_PATH=/usr/lib/x86_64-linux-gnu/cmake/Qt5 ..
  ```

### OpenCV not found
- **Issue**: `find_package(OpenCV REQUIRED) not found`
- **Solution**:
  ```bash
  # Install OpenCV
  apt-get install libopencv-dev
  ```

### CycloneDDS not found
- **Issue**: `CycloneDDS::ddscxx target not found`
- **Solution**:
  ```bash
  # Ensure CycloneDDS is built and installed
  export CMAKE_PREFIX_PATH=/usr/local:$CMAKE_PREFIX_PATH
  ```

## Environment Variables

### CMAKE_PREFIX_PATH
Default paths searched for dependencies:
- `/usr/local`
- `/usr/lib/x86_64-linux-gnu`
- `/usr/include`

### PKG_CONFIG_PATH
Set by CMakeLists.txt to:
```
/usr/local/lib/pkgconfig:$ENV{PKG_CONFIG_PATH}
```

## Output Structure

After build, binaries are created in `build/` directory:

```
build/
├── camera_publisher          # Camera to DDS
├── camera_subscriber         # DDS to Qt GUI
├── camera_subscriber_qml     # DDS to QML GUI (if enabled)
└── generated/
    ├── CameraImage.hpp       # IDL generated header
    └── CameraImage.cpp       # IDL generated implementation
```

## Installation

After building, optionally install binaries:

```bash
cmake --build . --target install

# Installs to CMAKE_INSTALL_PREFIX (default: /usr/local)
# Binaries go to CMAKE_INSTALL_PREFIX/bin
```

## Advanced: Custom CMake Flags

```bash
# Release build (optimized)
cmake -DCMAKE_BUILD_TYPE=Release ..

# Debug build (with symbols)
cmake -DCMAKE_BUILD_TYPE=Debug ..

# Custom install prefix
cmake -DCMAKE_INSTALL_PREFIX=/opt/camera-streaming ..

# Verbose output
cmake --build . --verbose
```

## CI/CD Integration

### GitHub Actions Example
```yaml
- name: Configure
  run: |
    mkdir build && cd build
    cmake -DBUILD_PUBLISHER=ON -DBUILD_SUBSCRIBER=ON ..

- name: Build
  run: |
    cd build
    make -j$(nproc)

- name: Test
  run: |
    cd build
    make test
```

### GitLab CI Example
```yaml
build:
  script:
    - mkdir build && cd build
    - cmake -DBUILD_PUBLISHER=ON -DBUILD_SUBSCRIBER=ON ..
    - make -j$(nproc)
  artifacts:
    paths:
      - build/camera_publisher
      - build/camera_subscriber
```

## Summary Table

| Option | Default | Publisher | Subscriber | QML Sub | Size |
|--------|---------|-----------|------------|---------|------|
| `BUILD_PUBLISHER=ON` | ON | ✓ | - | - | ~20MB |
| `BUILD_SUBSCRIBER=ON` | ON | - | ✓ | - | ~50MB |
| `BUILD_SUBSCRIBER_QML=ON` | OFF | - | - | ✓ | ~60MB |
| All three | - | ✓ | ✓ | ✓ | ~130MB |

For more details, see [CMakeLists.txt](CMakeLists.txt) and [DEPLOYMENT.md](DEPLOYMENT.md).
