cmake_minimum_required(VERSION 3.20)
project(dreamkit-frontend VERSION 1.0.0 LANGUAGES CXX)

# Set C++ standard
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

# Compiler flags
set(CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS} -Wall -Wextra")
set(CMAKE_CXX_FLAGS_DEBUG "${CMAKE_CXX_FLAGS_DEBUG} -g -O0")
set(CMAKE_CXX_FLAGS_RELEASE "${CMAKE_CXX_FLAGS_RELEASE} -O3")

# Qt configuration
set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTORCC ON)
set(CMAKE_AUTOUIC ON)

# Find Qt6 packages
find_package(Qt6 6.5 REQUIRED COMPONENTS
    Core
    Gui
    Qml
    Quick
    QuickControls2
    Multimedia
    MultimediaWidgets
    WebEngineQuick
    3DCore
    3DRender
    3DInput
    3DExtras
    Bluetooth
    Positioning
)

# Find other packages
find_package(Protobuf REQUIRED)
find_package(gRPC CONFIG REQUIRED)
find_package(Threads REQUIRED)

# Protocol Buffers and gRPC generation
set(PROTO_PATH "${CMAKE_SOURCE_DIR}/../proto")
set(PROTO_FILES "${PROTO_PATH}/services.proto")
set(GENERATED_PROTOBUF_PATH "${CMAKE_BINARY_DIR}/generated")

file(MAKE_DIRECTORY ${GENERATED_PROTOBUF_PATH})

# Generate gRPC and Protobuf files
add_custom_command(
    OUTPUT "${GENERATED_PROTOBUF_PATH}/services.pb.cc"
           "${GENERATED_PROTOBUF_PATH}/services.pb.h"
           "${GENERATED_PROTOBUF_PATH}/services.grpc.pb.cc"
           "${GENERATED_PROTOBUF_PATH}/services.grpc.pb.h"
    COMMAND protobuf::protoc
    ARGS --grpc_out "${GENERATED_PROTOBUF_PATH}"
         --cpp_out "${GENERATED_PROTOBUF_PATH}"
         -I "${PROTO_PATH}"
         --plugin=protoc-gen-grpc=$<TARGET_FILE:gRPC::grpc_cpp_plugin>
         "${PROTO_FILES}"
    DEPENDS "${PROTO_FILES}"
)

# Source files
set(SOURCES
    src/main.cpp
    src/application.cpp
    src/grpc/grpc_client.cpp
    src/grpc/service_clients/vehicle_data_client.cpp
    src/grpc/service_clients/camera_client.cpp
    src/grpc/service_clients/multimedia_client.cpp
    src/grpc/service_clients/projection_client.cpp
    src/models/vehicle_data_model.cpp
    src/models/media_source_model.cpp
    src/models/projection_model.cpp
    src/controllers/feature_controller.cpp
    src/controllers/hvac_controller.cpp
    src/controllers/multimedia_controller.cpp
    src/controllers/projection_controller.cpp
    src/utils/theme_manager.cpp
    src/utils/settings_manager.cpp
    ${GENERATED_PROTOBUF_PATH}/services.pb.cc
    ${GENERATED_PROTOBUF_PATH}/services.grpc.pb.cc
)

# Header files
set(HEADERS
    src/application.h
    src/grpc/grpc_client.h
    src/grpc/service_clients/vehicle_data_client.h
    src/grpc/service_clients/camera_client.h
    src/grpc/service_clients/multimedia_client.h
    src/grpc/service_clients/projection_client.h
    src/models/vehicle_data_model.h
    src/models/media_source_model.h
    src/models/projection_model.h
    src/controllers/feature_controller.h
    src/controllers/hvac_controller.h
    src/controllers/multimedia_controller.h
    src/controllers/projection_controller.h
    src/utils/theme_manager.h
    src/utils/settings_manager.h
)

# QML files
set(QML_FILES
    qml/main.qml
    qml/theme/Theme.qml
    qml/theme/ThemeManager.qml
    qml/theme/MaterialColors.qml
    qml/components/GlassCard.qml
    qml/components/FeatureTile.qml
    qml/components/AnimatedButton.qml
    qml/components/CircularGauge.qml
    qml/components/VideoPlayer.qml
    qml/screens/Dashboard.qml
    qml/screens/VehicleView3D.qml
    qml/screens/HVACScreen.qml
    qml/screens/MultimediaScreen.qml
    qml/screens/CameraView.qml
    qml/screens/ProjectionScreen.qml
    qml/screens/SettingsScreen.qml
    qml/animations/Transitions.qml
)

# Resources
qt_add_resources(RESOURCES
    resources/resources.qrc
)

# Create executable
qt_add_executable(${PROJECT_NAME}
    ${SOURCES}
    ${HEADERS}
    ${RESOURCES}
)

# Add QML module
qt_add_qml_module(${PROJECT_NAME}
    URI DreamKit
    VERSION 1.0
    QML_FILES ${QML_FILES}
)

# Include directories
target_include_directories(${PROJECT_NAME}
    PRIVATE
        ${CMAKE_CURRENT_SOURCE_DIR}/src
        ${GENERATED_PROTOBUF_PATH}
        ${Protobuf_INCLUDE_DIRS}
)

# Link libraries
target_link_libraries(${PROJECT_NAME}
    PRIVATE
        Qt6::Core
        Qt6::Gui
        Qt6::Qml
        Qt6::Quick
        Qt6::QuickControls2
        Qt6::Multimedia
        Qt6::MultimediaWidgets
        Qt6::WebEngineQuick
        Qt6::3DCore
        Qt6::3DRender
        Qt6::3DInput
        Qt6::3DExtras
        Qt6::Bluetooth
        Qt6::Positioning
        gRPC::grpc++
        protobuf::libprotobuf
        Threads::Threads
)

# Deployment
install(TARGETS ${PROJECT_NAME}
    BUNDLE DESTINATION .
    RUNTIME DESTINATION bin
)

qt_generate_deploy_qml_app_script(
    TARGET ${PROJECT_NAME}
    OUTPUT_SCRIPT deploy_script
    NO_UNSUPPORTED_PLATFORM_ERROR
)

install(SCRIPT ${deploy_script})

# Testing
enable_testing()
add_subdirectory(tests)
