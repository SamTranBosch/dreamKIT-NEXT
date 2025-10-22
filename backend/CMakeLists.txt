cmake_minimum_required(VERSION 3.16)
project(dreamkit-backend VERSION 1.0.0 LANGUAGES CXX)

# Set C++ standard
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# Options
option(WITH_GRPC "Build with gRPC support" ON)

# Find packages
find_package(Threads REQUIRED)

# Check for generated proto files
set(PROTO_GENERATED_DIR "${CMAKE_CURRENT_SOURCE_DIR}/generated")
if(EXISTS "${PROTO_GENERATED_DIR}/services.pb.h")
    message(STATUS "✅ Found generated proto files in ${PROTO_GENERATED_DIR}")
    set(HAVE_PROTO_FILES TRUE)

    # Try to find protobuf and grpc libraries
    find_package(Protobuf)
    if(Protobuf_FOUND)
        message(STATUS "✅ Found Protobuf: ${Protobuf_VERSION}")
        set(PROTO_LIBS ${Protobuf_LIBRARIES})
    endif()

    # Look for gRPC libraries
    find_library(GRPC_LIBRARY grpc++)
    find_library(GRPC_LIBRARY_C grpc)
    find_library(GRPCPP_REFLECTION grpc++_reflection)
    if(GRPC_LIBRARY)
        message(STATUS "✅ Found gRPC: ${GRPC_LIBRARY}")
        list(APPEND PROTO_LIBS ${GRPC_LIBRARY} ${GRPC_LIBRARY_C} ${GRPCPP_REFLECTION})
    endif()
else()
    message(WARNING "⚠️  Generated proto files not found in ${PROTO_GENERATED_DIR}")
    message(STATUS "Building in minimal mode without gRPC support")
    set(HAVE_PROTO_FILES FALSE)
endif()

# Source files
set(SOURCES
    src/main.cpp
    src/server/grpc_server.cpp
    src/server/services/vehicle_data_service_impl.cpp
    src/server/services/feature_service_impl.cpp
    src/server/services/camera_service_impl.cpp
    src/server/services/multimedia_service_impl.cpp
    src/server/services/bluetooth_service_impl.cpp
    src/server/services/radio_service_impl.cpp
    src/server/services/projection_service_impl.cpp
    src/server/services/streaming_service_impl.cpp
    src/server/services/system_service_impl.cpp
    src/hal/camera/v4l2_camera.cpp
    src/hal/camera/mock_camera.cpp
    src/kuksa/kuksa_client.cpp
    src/multimedia/media_manager.cpp
    src/multimedia/usb_media_scanner.cpp
    src/multimedia/bluetooth_audio.cpp
    src/multimedia/codec_handler.cpp
    src/projection/projection_manager.cpp
    src/projection/carplay_handler.cpp
    src/projection/android_auto_handler.cpp
    src/utils/logger.cpp
    src/utils/config_manager.cpp
    src/utils/thread_pool.cpp
    src/security/cert_manager.cpp
    src/security/auth_interceptor.cpp
)

# Add gRPC service implementations if WITH_GRPC is enabled
if(WITH_GRPC)
    list(APPEND SOURCES
        src/server/services/camera_service_grpc_impl.cpp
    )
endif()

# Add proto sources if available
if(HAVE_PROTO_FILES AND WITH_GRPC)
    list(APPEND SOURCES
        ${PROTO_GENERATED_DIR}/services.pb.cc
        ${PROTO_GENERATED_DIR}/services.grpc.pb.cc
    )
    message(STATUS "✅ Including gRPC proto implementations from ${PROTO_GENERATED_DIR}")
endif()

# Create executable
add_executable(${PROJECT_NAME} ${SOURCES})

# Include directories
target_include_directories(${PROJECT_NAME}
    PRIVATE
        ${CMAKE_CURRENT_SOURCE_DIR}/src
)

# Add proto includes if available
if(HAVE_PROTO_FILES)
    target_include_directories(${PROJECT_NAME}
        PRIVATE
            ${PROTO_GENERATED_DIR}
    )
    # Add protobuf include directories
    if(Protobuf_FOUND)
        target_include_directories(${PROJECT_NAME} PRIVATE ${Protobuf_INCLUDE_DIRS})
    endif()
endif()

# Compile definitions
if(HAVE_PROTO_FILES AND WITH_GRPC)
    target_compile_definitions(${PROJECT_NAME} PRIVATE HAVE_GRPC)
    message(STATUS "✅ gRPC support enabled")
else()
    message(STATUS "⚠️  Building without gRPC (demo mode)")
endif()

# Link libraries
target_link_libraries(${PROJECT_NAME}
    PRIVATE
        Threads::Threads
)

# Link proto libraries if available
if(HAVE_PROTO_FILES AND WITH_GRPC AND PROTO_LIBS)
    target_link_libraries(${PROJECT_NAME} PRIVATE ${PROTO_LIBS})
    message(STATUS "✅ Linking gRPC libraries: ${PROTO_LIBS}")
endif()

# Installation
install(TARGETS ${PROJECT_NAME}
    RUNTIME DESTINATION bin
)

install(DIRECTORY ${CMAKE_CURRENT_SOURCE_DIR}/config/
    DESTINATION etc/dreamkit
    FILES_MATCHING PATTERN "*.yaml"
)

# Print build summary
message(STATUS "========================================")
message(STATUS "  dreamKIT Backend Build Configuration")
message(STATUS "========================================")
message(STATUS "Build type: ${CMAKE_BUILD_TYPE}")
message(STATUS "C++ standard: ${CMAKE_CXX_STANDARD}")
message(STATUS "gRPC support: ${WITH_GRPC}")
if(HAVE_PROTO_FILES)
    message(STATUS "Proto files: ✅ Found")
else()
    message(STATUS "Proto files: ⚠️  Not found (run ./scripts/generate_proto.sh)")
endif()
message(STATUS "========================================")
