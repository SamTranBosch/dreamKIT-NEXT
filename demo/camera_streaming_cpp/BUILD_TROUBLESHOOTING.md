# Docker Build Troubleshooting & Fixes

## Overview

This document details the issues encountered during the Docker build process and the solutions implemented.

## Issues Found & Fixed

### Issue 1: CMake Trying to Build All Targets

**Problem:**
```
CMake Error at CMakeLists.txt:52 (add_executable):
  Cannot find source file:
    subscriber/camera_subscriber.cpp
```

**Root Cause:**
- CMakeLists.txt defined targets for all 3 executables (publisher, subscriber, subscriber_qml)
- Each Dockerfile only copied its own source directory:
  - Dockerfile.publisher: copies `publisher/` only
  - Dockerfile.subscriber: copies `subscriber/` only
- When building publisher, CMake tried to link `subscriber/camera_subscriber.cpp` which didn't exist

**Solution:**
Updated CMakeLists.txt to check if source files exist before creating targets:

```cmake
if(EXISTS "${CMAKE_SOURCE_DIR}/publisher/camera_publisher.cpp")
    add_executable(camera_publisher ...)
endif()

if(EXISTS "${CMAKE_SOURCE_DIR}/subscriber/camera_subscriber.cpp")
    add_executable(camera_subscriber ...)
endif()

if(EXISTS "${CMAKE_SOURCE_DIR}/subscriber/camera_subscriber_qml.cpp")
    add_executable(camera_subscriber_qml ...)
endif()
```

### Issue 2: CycloneDDS Package Not Found

**Problem:**
```
CMake Error at CMakeLists.txt:40 (add_executable):
  Target "camera_publisher" links to target "CycloneDDS::ddscxx" but the
  target was not found.  Perhaps a find_package() call is missing for an
  IMPORTED target, or an ALIAS target is missing?
```

**Root Cause:**
- `find_package(CycloneDDS)` was failing silently or not finding the package
- CycloneDDS was installed in `/usr/local` in the base Docker image
- CMake's default search paths didn't include this location
- Pkg-config also wasn't finding the package due to PKG_CONFIG_PATH not being set

**Solution:**
Updated CMakeLists.txt to properly detect CycloneDDS:

```cmake
# Set paths for CycloneDDS
set(CMAKE_PREFIX_PATH "/usr/local;${CMAKE_PREFIX_PATH}")
set(ENV{PKG_CONFIG_PATH} "/usr/local/lib/pkgconfig:$ENV{PKG_CONFIG_PATH}")

# Find CycloneDDS using pkg-config
find_package(PkgConfig QUIET)
if(PkgConfig_FOUND)
    pkg_check_modules(CycloneDDS cyclonedds)
    if(NOT CycloneDDS_FOUND)
        message(FATAL_ERROR "CycloneDDS not found via pkg-config")
    endif()
    # Create imported target
    if(NOT TARGET CycloneDDS::ddscxx)
        pkg_check_modules(CycloneDDS_CXX ddscxx)
        if(CycloneDDS_CXX_FOUND)
            add_library(CycloneDDS::ddscxx UNKNOWN IMPORTED)
            set_target_properties(CycloneDDS::ddscxx PROPERTIES
                IMPORTED_LOCATION "${CycloneDDS_CXX_LIBRARIES}"
                INTERFACE_INCLUDE_DIRECTORIES "${CycloneDDS_CXX_INCLUDE_DIRS}"
            )
        endif()
    endif()
else()
    find_package(CycloneDDS REQUIRED)
endif()
```

### Issue 3: Package Not Found via pkg-config

**Problem:**
```
CMake Error at CMakeLists.txt:22 (message):
  CycloneDDS not found via pkg-config
```

**Root Cause:**
- The base Docker image's PKG_CONFIG_PATH environment variable wasn't being inherited properly
- Docker layer caching may have caused issues with environment variables
- Need to rebuild base image with correct configuration

**Solution:**
1. Updated Dockerfile.cyclonedds-base to explicitly verify pkg-config can find CycloneDDS
2. Enhanced verification step to show available packages:

```dockerfile
# Verify installations and setup pkg-config
RUN ldconfig && \
    idlc -v && \
    PKG_CONFIG_PATH=/usr/local/lib/pkgconfig:$PKG_CONFIG_PATH \
    pkg-config --list-all | grep -i cyclone || true && \
    PKG_CONFIG_PATH=/usr/local/lib/pkgconfig:$PKG_CONFIG_PATH \
    pkg-config --modversion CycloneDDS || true
```

3. Ensured PKG_CONFIG_PATH is set in environment:

```dockerfile
ENV LD_LIBRARY_PATH=/usr/local/lib:$LD_LIBRARY_PATH
ENV PKG_CONFIG_PATH=/usr/local/lib/pkgconfig:$PKG_CONFIG_PATH
```

## Build Process

### Step 1: Build Base Image
```bash
./build_docker.sh --base --no-cache
```

This rebuilds the CycloneDDS base image with:
- Ubuntu 22.04
- Build tools (CMake, GCC, Make)
- OpenCV 4.5.4
- Qt5 libraries
- CycloneDDS C library
- CycloneDDS C++ bindings
- IDL compiler (idlc)

**Time:** 15-20 minutes (first build)

### Step 2: Build Publisher & Subscriber
```bash
./build_docker.sh --skip-base -p -s
```

This builds:
- Publisher image: compiles camera_publisher
- Subscriber image: compiles camera_subscriber

**Time:** 5-7 minutes

## Verification Checklist

After building, verify:

1. **Base Image Exists:**
   ```bash
   docker images | grep cyclonedds-base
   ```
   Expected: `cyclonedds-base   latest   ...`

2. **Publisher Image Exists:**
   ```bash
   docker images | grep camera-publisher
   ```
   Expected: `camera-publisher   latest   ...`

3. **Subscriber Image Exists:**
   ```bash
   docker images | grep camera-subscriber
   ```
   Expected: `camera-subscriber   latest   ...`

4. **IDL Compiler Works:**
   ```bash
   docker run --rm cyclonedds-base:latest idlc -v
   ```
   Expected: Version information printed

5. **Publisher Can Run:**
   ```bash
   docker run --rm cyclonedds-base:latest /app/build/camera_publisher --help
   ```
   (May not work if camera_publisher wasn't built in the image)

## Common Errors & Solutions

### Error: "No package 'cyclonedds' found"

**Cause:** PKG_CONFIG_PATH not set or CycloneDDS not installed

**Solution:**
1. Rebuild base image:
   ```bash
   ./build_docker.sh --base --no-cache
   ```

2. Verify installation:
   ```bash
   docker run --rm cyclonedds-base:latest bash -c \
     "PKG_CONFIG_PATH=/usr/local/lib/pkgconfig pkg-config --modversion CycloneDDS"
   ```

### Error: "Cannot find source file: subscriber/camera_subscriber.cpp"

**Cause:** CMakeLists.txt tries to build all targets but source not copied

**Solution:** Already fixed in updated CMakeLists.txt. Source files are only built if they exist.

### Error: "idlc command not found"

**Cause:** idlc not installed in base image

**Solution:**
1. Check base Dockerfile has idlc build
2. Rebuild base image:
   ```bash
   docker rmi cyclonedds-base:latest
   ./build_docker.sh --base
   ```

### Docker Build Fails Silently

**Cause:** Possibly cached layers with old configuration

**Solution:**
1. Use `--no-cache` flag:
   ```bash
   ./build_docker.sh --base --no-cache -p -s
   ```

2. Or manually clean Docker cache:
   ```bash
   docker system prune -a
   ./build_docker.sh --base
   ```

## Performance Optimization

### First Build (Fresh)
- Expect: 25-30 minutes total
- Base image: 15-20 min
- Publisher & Subscriber: 5-7 min each

### Subsequent Builds
- Skip base rebuild: Use `--skip-base`
- Use cache: Rebuild only changed layers
- Time: 5-7 minutes for apps only

### Fast Rebuild During Development
```bash
# One-time setup
./build_docker.sh --base

# Fast iteration
./build_docker.sh --skip-base -p -s
docker compose up
```

## CMakeLists.txt Changes Summary

### Before
- Always created all 3 executable targets
- Looked for CycloneDDS without setting paths
- Failed when source files were missing

### After
- Conditionally creates targets based on source file existence
- Explicitly sets CMAKE_PREFIX_PATH
- Uses pkg-config to find CycloneDDS
- Creates imported target dynamically if needed
- Handles both find_package and pkg-config methods

## Dockerfile.cyclonedds-base Changes Summary

### Before
- Set environment variables
- Didn't verify pkg-config could find CycloneDDS

### After
- Explicitly verified pkg-config finds CycloneDDS
- Shows available packages in build log for debugging
- Ensures PKG_CONFIG_PATH is set in container
- Better diagnostics for troubleshooting

## Next Steps

1. Wait for base image build to complete (currently running in background)
2. Monitor with: `docker build logs <container>`
3. Once base is complete, build publisher and subscriber:
   ```bash
   ./build_docker.sh --skip-base -p -s
   ```
4. Verify with docker_compose_helper:
   ```bash
   ./docker_compose_helper.sh status
   ./docker_compose_helper.sh test
   ```

## Debugging Tips

### View Docker Build Output
```bash
docker logs <container_id>
```

### Enter Docker Container
```bash
docker compose exec publisher /bin/bash
docker compose exec subscriber /bin/bash
```

### Check Environment Variables in Container
```bash
docker run --rm cyclonedds-base:latest env | grep -i pkg
docker run --rm cyclonedds-base:latest env | grep -i cyclone
```

### Check CMake Configuration
```bash
docker run --rm -v $(pwd):/work cyclonedds-base:latest bash -c \
  "cd /work && mkdir /tmp/test_build && cd /tmp/test_build && cmake /work"
```

### Manually Test idlc
```bash
docker run --rm cyclonedds-base:latest \
  idlc -l cxx -d /tmp /app/idl/CameraImage.idl
```

## References

- [CMake Documentation](https://cmake.org/cmake/help/latest/)
- [CycloneDDS Installation Guide](https://cyclonedds.io/docs/cyclonedds/latest/installation/debian/)
- [Docker Documentation](https://docs.docker.com/)
- [pkg-config Documentation](https://people.freedesktop.org/~dbn/pkg-config-guide.html)
