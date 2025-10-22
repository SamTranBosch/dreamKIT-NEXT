# Proto File Generation Optimization

This directory contains the gRPC/Protobuf service definitions and a separate Docker build process to pre-generate C++ code from the proto files.

## Why This Optimization?

The `services.proto` file changes infrequently, but regenerating the C++ code from it on every Docker build wastes time. By separating proto generation into its own Docker image, we:

1. **Build the proto image once** - Only rebuild when `services.proto` changes
2. **Reuse generated files** - Frontend and backend images copy pre-generated files
3. **Faster builds** - Skip protoc compilation on every build
4. **Smaller images** - No need for `protobuf-compiler` and `grpc_cpp_plugin` in build stages

## Build Workflow

### 1. Build Proto Generation Image (Only when services.proto changes)

```bash
cd proto
./build-proto-gen.sh
```

This creates the `dreamkit/proto-gen:latest` image containing pre-generated C++ files:
- `services.pb.h` / `services.pb.cc` - Protobuf messages
- `services.grpc.pb.h` / `services.grpc.pb.cc` - gRPC service stubs

### 2. Build Application Images (Use pre-generated proto files)

```bash
# Build frontend
cd /home/sdv-orin/working/dreamKIT-NEXT
docker build -f frontend/Dockerfile.simple -t dreamkit/frontend:camera-test .

# Build backend
docker build -f backend/Dockerfile.jetson-grpc -t dreamkit/backend:grpc .
```

Both Dockerfiles now:
- Copy pre-generated files from `dreamkit/proto-gen:latest`
- Skip the protoc compilation step
- Build faster without proto generation overhead

## Local Development

For local development (without Docker), CMake will still generate proto files at build time:

```bash
cd frontend
mkdir build && cd build
cmake -DCMAKE_BUILD_TYPE=Debug ..  # USE_PREGENERATED_PROTO=OFF by default
make
```

The CMakeLists files support both modes via the `USE_PREGENERATED_PROTO` option.

## File Structure

```
proto/
├── services.proto              # gRPC/Protobuf service definitions
├── Dockerfile.proto-gen        # Docker build for proto generation
├── build-proto-gen.sh          # Helper script to build proto image
└── README.md                   # This file
```

## When to Rebuild Proto Image

Rebuild `dreamkit/proto-gen:latest` when:
- `services.proto` is modified (new services, messages, or fields)
- Upgrading protobuf/gRPC versions
- Changing proto compiler flags

## Technical Details

The proto generation Dockerfile uses a multi-stage build:
1. **proto-generator** stage: Installs protoc and generates C++ files
2. **proto-artifacts** stage: Minimal `FROM scratch` image with only generated files

This keeps the final image small and ensures clean separation of concerns.
