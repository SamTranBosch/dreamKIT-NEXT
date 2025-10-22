cmake_minimum_required(VERSION 3.16)
project(camera_streaming_dds)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTORCC ON)
set(CMAKE_INCLUDE_CURRENT_DIR ON)

# Find required packages
find_package(OpenCV REQUIRED)
find_package(CycloneDDS REQUIRED)
find_package(Qt5 REQUIRED COMPONENTS Core Gui Widgets Qml Quick)

# IDL generation
set(IDL_FILE "${CMAKE_SOURCE_DIR}/idl/CameraImage.idl")
set(IDL_GEN_DIR "${CMAKE_BINARY_DIR}/generated")

file(MAKE_DIRECTORY ${IDL_GEN_DIR})

add_custom_command(
    OUTPUT ${IDL_GEN_DIR}/CameraImage.hpp ${IDL_GEN_DIR}/CameraImage.cpp
    COMMAND idlc -l cxx -d ${IDL_GEN_DIR} ${IDL_FILE}
    DEPENDS ${IDL_FILE}
    COMMENT "Generating C++ code from IDL"
)

add_custom_target(idl_generation ALL
    DEPENDS ${IDL_GEN_DIR}/CameraImage.hpp ${IDL_GEN_DIR}/CameraImage.cpp
)

# Include directories
include_directories(
    ${OpenCV_INCLUDE_DIRS}
    ${IDL_GEN_DIR}
)

# Publisher executable
add_executable(camera_publisher
    publisher/camera_publisher.cpp
    ${IDL_GEN_DIR}/CameraImage.cpp
)

target_link_libraries(camera_publisher
    ${OpenCV_LIBS}
    CycloneDDS::ddscxx
)

add_dependencies(camera_publisher idl_generation)

# Subscriber executable
add_executable(camera_subscriber
    subscriber/camera_subscriber.cpp
    ${IDL_GEN_DIR}/CameraImage.cpp
)

target_link_libraries(camera_subscriber
    ${OpenCV_LIBS}
    CycloneDDS::ddscxx
    Qt5::Core
    Qt5::Gui
    Qt5::Widgets
)

add_dependencies(camera_subscriber idl_generation)

# QML Subscriber executable
qt5_add_resources(QML_RESOURCES subscriber/qml.qrc)

add_executable(camera_subscriber_qml
    subscriber/camera_subscriber_qml.cpp
    ${IDL_GEN_DIR}/CameraImage.cpp
    ${QML_RESOURCES}
)

target_link_libraries(camera_subscriber_qml
    ${OpenCV_LIBS}
    CycloneDDS::ddscxx
    Qt5::Core
    Qt5::Gui
    Qt5::Qml
    Qt5::Quick
)

add_dependencies(camera_subscriber_qml idl_generation)

# Installation
install(TARGETS camera_publisher camera_subscriber camera_subscriber_qml
    RUNTIME DESTINATION bin
)
