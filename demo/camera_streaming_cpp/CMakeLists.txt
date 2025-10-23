cmake_minimum_required(VERSION 3.16)
project(camera_streaming_dds)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTORCC ON)
set(CMAKE_INCLUDE_CURRENT_DIR ON)

# Set paths for CycloneDDS
list(APPEND CMAKE_PREFIX_PATH "/usr/local")
set(CMAKE_PREFIX_PATH "/usr/local" ${CMAKE_PREFIX_PATH})

# Set pkg-config path
set(ENV{PKG_CONFIG_PATH} "/usr/local/lib/pkgconfig:$ENV{PKG_CONFIG_PATH}")
set(PKG_CONFIG_USE_CMAKE_PREFIX_PATH ON)

# Option to build only specific targets
option(BUILD_PUBLISHER "Build camera publisher" ON)
option(BUILD_SUBSCRIBER "Build camera subscriber" ON)
option(BUILD_SUBSCRIBER_QML "Build camera subscriber with QML UI" OFF)

# Find required packages - conditionally based on what we're building
find_package(OpenCV REQUIRED)

# Qt5 is only needed for subscriber builds
if(BUILD_SUBSCRIBER OR BUILD_SUBSCRIBER_QML)
    find_package(Qt5 REQUIRED COMPONENTS Core Gui Widgets Qml Quick)
else()
    find_package(Qt5 QUIET COMPONENTS Core Gui Widgets Qml Quick)
endif()

# Find CycloneDDS - try multiple methods
find_package(CycloneDDS QUIET)
if(NOT CycloneDDS_FOUND)
    # Try using pkg-config
    find_package(PkgConfig QUIET)
    if(PkgConfig_FOUND)
        pkg_check_modules(CycloneDDS QUIET cyclonedds-cxx)
        if(NOT CycloneDDS_FOUND)
            pkg_check_modules(CycloneDDS QUIET ddscxx)
        endif()
    endif()
endif()

# If still not found, manually create the imported target
if(NOT TARGET CycloneDDS::ddscxx)
    # Try to find the library manually
    find_library(DDSCXX_LIB NAMES ddscxx ddscxx-0 ddscxx-1
        PATHS /usr/local/lib /usr/lib /usr/lib/x86_64-linux-gnu
        NO_DEFAULT_PATH)

    # Try multiple include dir patterns
    find_path(DDSCXX_INCLUDE_DIR NAMES dds/dds.hpp
        PATHS /usr/local/include /usr/include
        NO_DEFAULT_PATH)

    # If still not found, try looking for ddscxx/dds/dds.hpp
    if(NOT DDSCXX_INCLUDE_DIR)
        find_path(DDSCXX_INCLUDE_DIR NAMES ddscxx/dds/dds.hpp
            PATHS /usr/local/include /usr/include
            NO_DEFAULT_PATH)
        # If found with ddscxx prefix, remove it
        if(DDSCXX_INCLUDE_DIR)
            string(REPLACE "/ddscxx" "" DDSCXX_INCLUDE_DIR "${DDSCXX_INCLUDE_DIR}")
        endif()
    endif()

    if(DDSCXX_LIB AND DDSCXX_INCLUDE_DIR)
        message(STATUS "Found CycloneDDS C++ library at ${DDSCXX_LIB}")
        message(STATUS "Found CycloneDDS C++ includes at ${DDSCXX_INCLUDE_DIR}")
        add_library(CycloneDDS::ddscxx UNKNOWN IMPORTED)
        set_target_properties(CycloneDDS::ddscxx PROPERTIES
            IMPORTED_LOCATION "${DDSCXX_LIB}"
            INTERFACE_INCLUDE_DIRECTORIES "${DDSCXX_INCLUDE_DIR};/usr/local/include"
        )
        # Also link against base CycloneDDS library
        find_library(DDSC_LIB NAMES ddsc ddsc-0 ddsc-1
            PATHS /usr/local/lib /usr/lib /usr/lib/x86_64-linux-gnu
            NO_DEFAULT_PATH)
        if(DDSC_LIB)
            set_target_properties(CycloneDDS::ddscxx PROPERTIES
                INTERFACE_LINK_LIBRARIES "${DDSC_LIB}"
            )
        endif()
    else()
        message(FATAL_ERROR "CycloneDDS C++ bindings not found. Searched:\n"
                "  Library: ${DDSCXX_LIB}\n"
                "  Include dir: ${DDSCXX_INCLUDE_DIR}\n"
                "  Library paths: /usr/local/lib, /usr/lib, /usr/lib/x86_64-linux-gnu\n"
                "  Include paths: /usr/local/include, /usr/include\n"
                "  Please ensure CycloneDDS C++ bindings are installed.")
    endif()
endif()

message(STATUS "CycloneDDS found: ${CycloneDDS_FOUND}")
if(TARGET CycloneDDS::ddscxx)
    message(STATUS "Target CycloneDDS::ddscxx is available")
endif()

# IDL generation
set(IDL_FILE "${CMAKE_SOURCE_DIR}/idl/CameraImage.idl")
set(IDL_GEN_DIR "${CMAKE_BINARY_DIR}/generated")

file(MAKE_DIRECTORY ${IDL_GEN_DIR})

add_custom_command(
    OUTPUT ${IDL_GEN_DIR}/CameraImage.hpp ${IDL_GEN_DIR}/CameraImage.cpp
    COMMAND ${CMAKE_COMMAND} -E make_directory ${IDL_GEN_DIR}
    COMMAND idlc -l cxx -o ${IDL_GEN_DIR} ${IDL_FILE}
    WORKING_DIRECTORY ${CMAKE_BINARY_DIR}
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
    /usr/local/include/ddscxx
    /usr/local/include
    /usr/include/ddscxx
    /usr/include
)

# Publisher executable
if(BUILD_PUBLISHER AND EXISTS "${CMAKE_SOURCE_DIR}/publisher/camera_publisher.cpp")
    add_executable(camera_publisher
        publisher/camera_publisher.cpp
        ${IDL_GEN_DIR}/CameraImage.cpp
    )

    target_link_libraries(camera_publisher
        ${OpenCV_LIBS}
        CycloneDDS::ddscxx
    )

    add_dependencies(camera_publisher idl_generation)
    message(STATUS "Publisher target will be built")
endif()

# Subscriber executable
if(BUILD_SUBSCRIBER AND EXISTS "${CMAKE_SOURCE_DIR}/subscriber/camera_subscriber.cpp")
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
    message(STATUS "Subscriber target will be built")
endif()

# QML Subscriber executable
if(BUILD_SUBSCRIBER_QML AND EXISTS "${CMAKE_SOURCE_DIR}/subscriber/camera_subscriber_qml.cpp")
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
    message(STATUS "QML Subscriber target will be built")
endif()

# Installation (only install targets that were built)
if(TARGET camera_publisher)
    install(TARGETS camera_publisher RUNTIME DESTINATION bin)
endif()
if(TARGET camera_subscriber)
    install(TARGETS camera_subscriber RUNTIME DESTINATION bin)
endif()
if(TARGET camera_subscriber_qml)
    install(TARGETS camera_subscriber_qml RUNTIME DESTINATION bin)
endif()
