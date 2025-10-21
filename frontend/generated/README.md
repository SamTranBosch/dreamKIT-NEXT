# Generated Proto Files

These files are auto-generated from `proto/services.proto` using the proto-builder Docker image.

## Files:
- `include/services.pb.h` - Protobuf message headers
- `include/services.grpc.pb.h` - gRPC service headers
- `src/services.pb.cc` - Protobuf message implementations
- `src/services.grpc.pb.cc` - gRPC service implementations

## Re-generation:
To regenerate these files after modifying `proto/services.proto`:
```bash
./scripts/generate_proto.sh
```

## Usage in CMake:
```cmake
include_directories(${CMAKE_SOURCE_DIR}/generated/include)
add_executable(your-app ${CMAKE_SOURCE_DIR}/generated/src/services.pb.cc ...)
```

**Do not edit these files manually - they are auto-generated!**
