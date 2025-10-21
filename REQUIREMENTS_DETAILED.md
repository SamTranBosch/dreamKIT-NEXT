# Detailed Requirements Document: Modern Automotive IVI System
**Version:** 3.0
**Date:** 2025-10-20
**Target Platform:** NVIDIA Jetson Orin

---

## Table of Contents
1. [Executive Summary](#executive-summary)
2. [Modern UI/UX Requirements](#modern-uiux-requirements)
3. [Frontend Project Specifications](#frontend-project-specifications)
4. [Backend Project Specifications](#backend-project-specifications)
5. [Technical Architecture](#technical-architecture)
6. [Performance Requirements](#performance-requirements)
7. [Development Standards](#development-standards)

---

## 1. Executive Summary

This document extends the base requirements with specific implementation details for creating a production-ready, modern IVI system optimized for NVIDIA Jetson Orin hardware.

### Key Objectives:
- ✨ **Modern UI**: Implement contemporary design patterns (Material Design 3, Fluent Design)
- ⚡ **Performance**: Target 60 FPS UI, <100ms input latency, <150ms camera latency
- 🔒 **Safety**: Implement speed-based safety interlocks per automotive standards
- 📱 **Integration**: Full support for CarPlay, Android Auto, streaming services
- 🎨 **Customization**: Themeable, brandable interface with day/night modes

---

## 2. Modern UI/UX Requirements

### 2.1 Visual Design System

#### Color Palette
- **Primary Colors**: Customizable brand colors with automatic contrast checking
- **Dark Mode**: OLED-optimized dark theme for night driving (reduces eye strain)
- **High Contrast Mode**: Enhanced visibility for bright sunlight conditions
- **Accent Colors**: Dynamic accent colors that adapt to vehicle state (e.g., red when in reverse)

#### Typography
- **Font Family**: San Francisco Pro / Roboto with automotive-optimized weights
- **Size Scale**:
  - Display: 48-64px (Critical info like speed)
  - Headline: 32-40px (Section headers)
  - Body: 18-24px (Standard text)
  - Caption: 14-16px (Secondary info)
- **Line Height**: 1.5 for readability at glance speeds

#### Visual Effects
- **Glassmorphism**: Frosted glass effect for overlays and cards
- **Shadows**: Multi-layer shadows for depth perception
- **Blur**: Context-appropriate background blur (8-16px)
- **Gradients**: Subtle gradients for visual hierarchy
- **Animations**:
  - Easing: Cubic bezier (0.4, 0.0, 0.2, 1) for smooth transitions
  - Duration: 200-300ms for UI transitions, 150ms for micro-interactions

### 2.2 Layout & Navigation

#### Main Dashboard
```
┌─────────────────────────────────────────────────┐
│  🚗 Vehicle Status    🌡️ 22°C    ⚡ CarPlay    │ ← Status Bar (60px)
├─────────────────────────────────────────────────┤
│                                                 │
│   ┌──────┐  ┌──────┐  ┌──────┐  ┌──────┐     │
│   │ 3D   │  │ HVAC │  │Media │  │ Nav  │     │ ← Feature Grid
│   │Model │  │      │  │      │  │      │     │   (Adaptive 2x2 or 3x3)
│   └──────┘  └──────┘  └──────┘  └──────┘     │
│                                                 │
│   ┌──────┐  ┌──────┐  ┌──────┐  ┌──────┐     │
│   │Radio │  │Camera│  │ Apps │  │Settings│    │
│   └──────┘  └──────┘  └──────┘  └──────┘     │
│                                                 │
├─────────────────────────────────────────────────┤
│  Speed: 65 km/h  │  RPM: 2500  │  Fuel: 45%   │ ← Quick Info Bar (80px)
└─────────────────────────────────────────────────┘
```

#### Navigation Patterns
- **Tab Bar**: Bottom navigation for primary features (5-7 items max)
- **Drawer**: Side drawer for settings and secondary features
- **Modal Overlays**: Context-specific controls (e.g., quick HVAC adjust)
- **Breadcrumbs**: Clear navigation hierarchy for deep menus

### 2.3 Interaction Design

#### Touch Targets
- **Minimum Size**: 48x48 dp (automotive-grade: 60x60 dp recommended)
- **Spacing**: 8dp minimum between interactive elements
- **Hit Area**: Extended 8dp beyond visual bounds

#### Gestures
- **Swipe**: Navigate between screens, dismiss cards
- **Long Press**: Context menus, additional options
- **Pinch**: Zoom on maps, 3D model
- **Double Tap**: Quick actions (e.g., skip track)

#### Feedback
- **Visual**: State changes (hover, pressed, disabled)
- **Audio**: Subtle UI sounds (clicks, alerts)
- **Haptic**: Tactile feedback for critical actions (when hardware supports)

### 2.4 Responsive Design

#### Screen Size Support
| Size Class | Resolution | Density | Layout |
|------------|-----------|---------|---------|
| Small | 1024x600 | 160dpi | 2x2 grid |
| Medium | 1280x720 | 180dpi | 2x3 grid |
| Large | 1920x1080 | 200dpi | 3x3 grid |
| XLarge | 2560x1440 | 240dpi | 4x3 grid |

#### Orientation
- **Primary**: Landscape (16:9, 16:10 aspect ratios)
- **Portrait**: Optional support for vertical displays

### 2.5 Accessibility

- **WCAG 2.1 Level AA**: Minimum 4.5:1 contrast ratio for text
- **Font Scaling**: Support 100%-150% text size adjustments
- **Voice Control**: Integration points for voice commands
- **Reduced Motion**: Option to disable animations
- **Color Blind Modes**: Deuteranopia, Protanopia, Tritanopia filters

---

## 3. Frontend Project Specifications

### 3.1 Technology Stack

**Core Framework:**
- Qt 6.5+ (LTS version)
- C++17/20
- QML + QtQuick for UI
- QtQuick.Controls 2 (Material style)

**Additional Qt Modules:**
- Qt3D (for 3D vehicle model)
- QtMultimedia (audio/video playback)
- QtWebEngine (for streaming apps)
- QtSensors (accelerometer, gyroscope)
- QtPositioning (GPS integration)
- QtBluetooth (BT connectivity)

**Build System:**
- CMake 3.20+
- Conan 2.0 (dependency management)

### 3.2 Project Structure

```
frontend/
├── CMakeLists.txt
├── conanfile.txt
├── src/
│   ├── main.cpp
│   ├── application.h/cpp
│   ├── grpc/
│   │   ├── grpc_client.h/cpp         # gRPC client wrapper
│   │   └── service_clients/           # Per-service clients
│   ├── models/                        # QAbstractListModel implementations
│   │   ├── vehicle_data_model.h/cpp
│   │   ├── media_source_model.h/cpp
│   │   └── projection_model.h/cpp
│   ├── controllers/                   # Business logic controllers
│   │   ├── feature_controller.h/cpp
│   │   ├── hvac_controller.h/cpp
│   │   ├── multimedia_controller.h/cpp
│   │   └── projection_controller.h/cpp
│   └── utils/
│       ├── theme_manager.h/cpp
│       └── settings_manager.h/cpp
├── qml/
│   ├── main.qml
│   ├── theme/
│   │   ├── Theme.qml                  # Color palette, sizes
│   │   ├── ThemeManager.qml
│   │   └── MaterialColors.qml
│   ├── components/                    # Reusable components
│   │   ├── GlassCard.qml              # Glassmorphism card
│   │   ├── FeatureTile.qml            # Dashboard tile
│   │   ├── AnimatedButton.qml
│   │   ├── CircularGauge.qml
│   │   └── VideoPlayer.qml
│   ├── screens/                       # Full-screen views
│   │   ├── Dashboard.qml
│   │   ├── VehicleView3D.qml
│   │   ├── HVACScreen.qml
│   │   ├── MultimediaScreen.qml
│   │   ├── CameraView.qml
│   │   ├── ProjectionScreen.qml
│   │   └── SettingsScreen.qml
│   └── animations/
│       └── Transitions.qml
├── resources/
│   ├── images/
│   ├── icons/                         # SVG icons
│   ├── fonts/
│   ├── models/                        # 3D models (.obj, .gltf)
│   └── shaders/                       # GLSL shaders
└── tests/
    ├── unit/
    └── integration/
```

### 3.3 Key Features Implementation

#### 3.3.1 Main Dashboard
**File:** `qml/screens/Dashboard.qml`
- Grid layout with animated feature tiles
- Real-time vehicle status display (speed, RPM, fuel, temp)
- Quick-access widgets (climate, media controls)
- Notification center for alerts

#### 3.3.2 3D Vehicle Model
**File:** `qml/screens/VehicleView3D.qml`
- Interactive 3D model using Qt3D
- State visualization (doors, lights, windows)
- 360° rotation with touch/gesture control
- Hotspots for detailed info

#### 3.3.3 HVAC Control
**File:** `qml/screens/HVACScreen.qml`
- Dual-zone temperature control
- Animated airflow visualization
- Fan speed radial control
- Seat heating/cooling controls

#### 3.3.4 Multimedia Center
**File:** `qml/screens/MultimediaScreen.qml`
- Unified interface for all media sources
- Album art display with blur background
- Waveform visualization
- Source switcher (USB, BT, Radio, Streaming)

#### 3.3.5 Camera View
**File:** `qml/screens/CameraView.qml`
- Low-latency video stream display
- Dynamic guidelines overlay
- PiP (Picture-in-Picture) mode
- Automatic activation on reverse gear

#### 3.3.6 Projection Screen
**File:** `qml/screens/ProjectionScreen.qml`
- Full-screen video rendering
- Touch event capture and forwarding
- Connection status indicator
- Fallback UI when disconnected

### 3.4 State Management

**Pattern:** Model-View-Controller (MVC)
- **Models**: Qt models (QAbstractListModel) for data binding
- **Views**: QML files for UI rendering
- **Controllers**: C++ classes for business logic and gRPC communication

**Data Flow:**
```
gRPC Stream → Controller → Update Model → QML reacts via bindings
User Input → QML Signal → Controller → gRPC Call → Backend
```

### 3.5 Performance Optimizations

- **Lazy Loading**: Load screens on-demand
- **Image Caching**: QML Image cache + custom caching layer
- **Shader Effects**: Use GPU for visual effects
- **Object Pooling**: Reuse ListView/GridView delegates
- **Async Operations**: Background threads for heavy tasks
- **FPS Monitoring**: Built-in FPS overlay (debug mode)

---

## 4. Backend Project Specifications

### 4.1 Technology Stack

**Core:**
- C++17/20
- gRPC 1.50+
- Protocol Buffers 3.21+

**Key Libraries:**
- **Kuksa Client**: C++ SDK for VSS (Vehicle Signal Specification)
- **V4L2**: Camera capture
- **ALSA/PulseAudio**: Audio routing
- **BlueZ**: Bluetooth stack
- **libusb**: USB device access
- **OpenSSL**: TLS/mTLS support

**Build System:**
- CMake 3.20+
- Conan 2.0

### 4.2 Project Structure

```
backend/
├── CMakeLists.txt
├── conanfile.txt
├── src/
│   ├── main.cpp
│   ├── server/
│   │   ├── grpc_server.h/cpp          # Async gRPC server
│   │   └── services/                  # gRPC service implementations
│   │       ├── feature_service_impl.h/cpp
│   │       ├── camera_service_impl.h/cpp
│   │       ├── vehicle_data_service_impl.h/cpp
│   │       ├── multimedia_service_impl.h/cpp
│   │       └── projection_service_impl.h/cpp
│   ├── hal/                            # Hardware Abstraction Layer
│   │   ├── camera/
│   │   │   ├── camera_interface.h
│   │   │   └── v4l2_camera.h/cpp
│   │   ├── audio/
│   │   │   ├── audio_interface.h
│   │   │   └── pulse_audio.h/cpp
│   │   ├── bluetooth/
│   │   │   ├── bluetooth_interface.h
│   │   │   └── bluez_adapter.h/cpp
│   │   ├── usb/
│   │   │   ├── usb_interface.h
│   │   │   └── libusb_manager.h/cpp
│   │   └── radio/
│   │       ├── radio_interface.h
│   │       └── radio_tuner.h/cpp
│   ├── kuksa/
│   │   ├── kuksa_client.h/cpp         # VSS signal management
│   │   └── vss_signals.h              # Signal definitions
│   ├── multimedia/
│   │   ├── media_manager.h/cpp        # Media source aggregation
│   │   ├── usb_media_scanner.h/cpp
│   │   ├── bluetooth_audio.h/cpp
│   │   └── codec_handler.h/cpp
│   ├── projection/
│   │   ├── projection_manager.h/cpp
│   │   ├── carplay_handler.h/cpp
│   │   └── android_auto_handler.h/cpp
│   ├── utils/
│   │   ├── logger.h/cpp
│   │   ├── config_manager.h/cpp
│   │   └── thread_pool.h/cpp
│   └── security/
│       ├── cert_manager.h/cpp
│       └── auth_interceptor.h/cpp
├── config/
│   ├── server_config.yaml
│   └── hal_config.yaml
└── tests/
    ├── unit/
    ├── integration/
    └── mocks/
```

### 4.3 Service Implementations

#### 4.3.1 gRPC Server Architecture
- **Async Server**: CompletionQueue-based for high concurrency
- **Thread Pool**: Configurable worker threads (default: 4-8)
- **Connection Management**: Connection pooling, health checks
- **Error Handling**: Structured error codes, automatic retries

#### 4.3.2 Kuksa Integration
**Subscribed Signals:**
- `Vehicle.Speed`
- `Vehicle.Powertrain.CombustionEngine.Speed` (RPM)
- `Vehicle.Chassis.SteeringWheel.Angle`
- `Vehicle.Chassis.ParkingBrake.IsEngaged`
- `Vehicle.Body.Lights.*` (all light signals)
- `Vehicle.Cabin.HVAC.*` (climate signals)

**Published Signals:**
- `Vehicle.Cabin.Infotainment.Media.*`
- `Vehicle.Cabin.HVAC.*` (control commands)

#### 4.3.3 Camera Service
- V4L2 capture at 30 FPS (1280x720)
- Hardware MJPEG encoding (if supported) or CPU encoding
- Streaming via gRPC server-side streaming
- Automatic resource cleanup when stream ends

#### 4.3.4 Multimedia Service
- Multi-source aggregation (USB, BT, Radio)
- Playlist management (M3U parsing)
- Metadata extraction (ID3, FLAC tags)
- Audio routing to vehicle speakers

#### 4.3.5 Projection Service
- USB/Wi-Fi device discovery
- Protocol negotiation (iAP2 for CarPlay, AOAv2 for Android Auto)
- H.264 video decoding (hardware-accelerated on Jetson)
- Input event translation and forwarding

### 4.4 Hardware Abstraction Layer (HAL)

**Design Pattern:** Abstract Factory + Strategy
- Interface classes define contracts
- Concrete implementations for specific hardware
- Dependency injection for testing with mocks

**Example:**
```cpp
class CameraInterface {
public:
    virtual bool open(const std::string& device) = 0;
    virtual std::vector<uint8_t> captureFrame() = 0;
    virtual void close() = 0;
    virtual ~CameraInterface() = default;
};

class V4L2Camera : public CameraInterface {
    // Platform-specific implementation
};
```

### 4.5 Configuration Management

**Format:** YAML
**Example (`server_config.yaml`):**
```yaml
server:
  host: "0.0.0.0"
  port: 50051
  tls:
    enabled: true
    cert_path: "/etc/certs/server.crt"
    key_path: "/etc/certs/server.key"

kuksa:
  host: "kuksa-databroker"
  port: 55555

hal:
  camera:
    device: "/dev/video0"
    width: 1280
    height: 720
    fps: 30
  audio:
    sink: "pulse"
  bluetooth:
    adapter: "hci0"
```

---

## 5. Technical Architecture

### 5.1 Container Architecture

```
┌──────────────────┐         ┌──────────────────┐
│  Frontend (FE)   │◄───────►│   Backend (BE)   │
│   Qt 6 + QML     │  gRPC   │    C++ Server    │
│   Port: 8080     │ :50051  │   Multi-threaded │
└──────────────────┘         └──────────────────┘
                                      │
                                      │ gRPC
                                      ▼
                             ┌──────────────────┐
                             │ Kuksa Databroker │
                             │    :55555        │
                             └──────────────────┘
                                      │
                                      │ CAN/SOME-IP
                                      ▼
                             ┌──────────────────┐
                             │  Vehicle ECUs    │
                             └──────────────────┘
```

### 5.2 Network Configuration

**Docker Network:** `ivi-network` (bridge mode)
- `frontend`: 172.20.0.10
- `backend`: 172.20.0.20
- `kuksa-databroker`: 172.20.0.30

**Port Mapping:**
- Frontend: `8080:8080` (optional web UI)
- Backend: `50051:50051` (gRPC)
- Kuksa: `55555:55555` (internal only)

### 5.3 Data Flow Examples

#### Example 1: Speed Update
```
1. Vehicle ECU → CAN Bus → Kuksa Databroker
2. Databroker → gRPC Subscription → Backend (kuksa_client)
3. Backend → gRPC Stream → Frontend (VehicleDataService)
4. Frontend → Update VehicleDataModel → QML binding updates
5. QML → UI renders new speed value
```

#### Example 2: HVAC Control
```
1. User touches temp up button in QML
2. QML → Signal → HvacController (C++)
3. Controller → gRPC call → Backend (SetHvacCommand)
4. Backend → Kuksa publish → Databroker
5. Databroker → HVAC ECU → Physical change
6. (Feedback loop: ECU → Databroker → Backend → Frontend)
```

---

## 6. Performance Requirements

### 6.1 Jetson Orin Optimization

**Target Hardware:** NVIDIA Jetson Orin Nano/NX/AGX

**GPU Utilization:**
- Qt rendering: Use EGL backend for zero-copy GPU rendering
- Video decoding: NVDEC hardware acceleration
- 3D model: OpenGL ES 3.2 shaders

**CPU Scheduling:**
- Real-time priority for camera streaming thread
- Normal priority for UI thread
- Background priority for media scanning

**Memory Management:**
- Shared memory for video frames (avoid copies)
- Object pooling for frequent allocations
- Memory-mapped files for large media libraries

### 6.2 Benchmarks

| Metric | Target | Measurement Method |
|--------|--------|-------------------|
| UI Frame Rate | 60 FPS | QML FPS overlay |
| Camera Latency | <150ms | Timestamp diff |
| gRPC Call Latency | <10ms | Interceptor timing |
| Cold Boot Time | <5s | systemd-analyze |
| Feature Switch Time | <300ms | User perception |
| Memory Usage (FE) | <512MB | ps/top |
| Memory Usage (BE) | <256MB | ps/top |
| CPU Usage (idle) | <10% | top |
| CPU Usage (active) | <60% | top |

---

## 7. Development Standards

### 7.1 Code Style

**C++:**
- **Standard:** Google C++ Style Guide
- **Formatter:** clang-format (config provided)
- **Linter:** clang-tidy

**QML:**
- **Naming:** PascalCase for components, camelCase for properties
- **Indentation:** 4 spaces
- **Max Line Length:** 120 characters

### 7.2 Documentation

**In-Code:**
- Doxygen comments for all public APIs
- README in each major directory

**External:**
- API documentation (generated from .proto files)
- Architecture Decision Records (ADRs)
- User manual / Integration guide

### 7.3 Testing Strategy

**Unit Tests:**
- Qt Test framework for frontend
- Google Test for backend
- Mock gRPC services for isolated testing
- Target: >80% code coverage

**Integration Tests:**
- Docker Compose test environment
- gRPC contract testing
- Kuksa mock for VSS signals

**E2E Tests:**
- Manual test procedures for hardware features
- Automated UI testing with Qt Test (where possible)

### 7.4 Version Control

**Branching Strategy:** GitFlow
- `main`: Production-ready code
- `develop`: Integration branch
- `feature/*`: Feature development
- `release/*`: Release preparation
- `hotfix/*`: Production fixes

**Commit Convention:** Conventional Commits
```
feat(frontend): add glassmorphism effect to cards
fix(backend): resolve camera resource leak
docs(api): update gRPC service documentation
```

### 7.5 CI/CD Pipeline

**Stages:**
1. **Lint**: clang-format check, clang-tidy
2. **Build**: Multi-arch Docker builds (arm64 for Jetson)
3. **Test**: Unit + Integration tests
4. **Scan**: Security vulnerability scan (Trivy)
5. **Publish**: Push images to registry
6. **Deploy**: Automated deployment to test device

---

## Appendix A: Third-Party Licenses

- **Qt**: Commercial or LGPL v3
- **gRPC**: Apache 2.0
- **Kuksa**: Apache 2.0
- **Material Icons**: Apache 2.0

---

## Appendix B: Reference Hardware

**Minimum Specifications:**
- **SoC**: NVIDIA Jetson Orin Nano (6-core ARM, 1024 CUDA cores)
- **RAM**: 8GB LPDDR5
- **Storage**: 64GB eMMC
- **Display**: 10.1" 1920x1200 IPS touchscreen
- **Connectivity**: Wi-Fi 6, BT 5.2, USB 3.0, CAN FD

---

*Document prepared for dreamKIT-NEXT project development.*
