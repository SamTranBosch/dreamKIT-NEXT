# 🚗 dreamKIT-NEXT - Start Here

Welcome to the dreamKIT-NEXT Automotive IVI System!

## 📖 Documentation Index

Choose the document that best fits your needs:

### For New Users
👉 **[PROJECT_README.md](PROJECT_README.md)** - Start here!
   - Project overview and features
   - Quick start guide
   - Architecture overview
   - Technology stack

### For Developers
👉 **[QUICK_REFERENCE.md](QUICK_REFERENCE.md)** - Daily reference
   - Common commands
   - Configuration locations
   - Troubleshooting tips
   - Development workflow

### For Setup & Installation
👉 **[docs/GETTING_STARTED.md](docs/GETTING_STARTED.md)** - Complete setup guide
   - System requirements
   - Installation steps
   - Configuration guide
   - Testing procedures

### For Understanding the Project
👉 **[REQUIREMENTS_DETAILED.md](REQUIREMENTS_DETAILED.md)** - Full specifications
   - Modern UI/UX requirements
   - Technical specifications
   - Performance targets
   - Feature descriptions

👉 **[IMPLEMENTATION_SUMMARY.md](IMPLEMENTATION_SUMMARY.md)** - Implementation details
   - What was implemented
   - Project statistics
   - Architecture highlights
   - Next steps

### Original Requirements
👉 **[README.md](README.md)** - Original project requirements document
   - Base requirements from project brief
   - System architecture overview
   - Feature list

---

## 🚀 Quick Start (TL;DR)

```bash
# 1. Build the system
docker compose build

# 2. Start all services
docker compose up -d

# 3. View logs
docker compose logs -f

# 4. Access the UI on your connected display
# Backend gRPC: localhost:50051
# Kuksa VSS: localhost:55555

# 5. Stop the system
docker compose down
```

---

## 📂 Project Structure

```
dreamKIT-NEXT/
├── 📘 START_HERE.md              ← You are here
├── 📗 PROJECT_README.md           ← Main project documentation
├── 📕 QUICK_REFERENCE.md         ← Quick commands & tips
├── 📙 IMPLEMENTATION_SUMMARY.md  ← Implementation details
├── 📓 REQUIREMENTS_DETAILED.md   ← Full specifications
├── 📖 README.md                  ← Original requirements
│
├── 🏗️ backend/                   ← C++ Backend Server
├── 🎨 frontend/                  ← Qt6/QML Frontend
├── 📡 proto/                     ← gRPC API Definitions
├── 📚 docs/                      ← Additional documentation
├── 🔧 scripts/                   ← Build & deployment scripts
├── 🐳 docker-compose.yml         ← Service orchestration
└── ⚙️ .github/workflows/         ← CI/CD automation
```

---

## 🎯 What Can You Do?

### I want to...

**Run the system**
→ See [QUICK_REFERENCE.md](QUICK_REFERENCE.md#-quick-commands)

**Understand the architecture**
→ See [PROJECT_README.md](PROJECT_README.md#architecture)

**Set up my development environment**
→ See [docs/GETTING_STARTED.md](docs/GETTING_STARTED.md#quick-start)

**Customize the UI**
→ Edit `frontend/qml/` files, see [REQUIREMENTS_DETAILED.md](REQUIREMENTS_DETAILED.md#modern-uiux-requirements)

**Add a new feature**
→ See [PROJECT_README.md](PROJECT_README.md#adding-a-new-feature)

**Deploy to production**
→ See [IMPLEMENTATION_SUMMARY.md](IMPLEMENTATION_SUMMARY.md#next-steps-for-production)

**Troubleshoot issues**
→ See [QUICK_REFERENCE.md](QUICK_REFERENCE.md#-common-issues--solutions)

---

## ✨ Key Features

- ✅ Modern Material Design 3 UI with glassmorphism
- ✅ Real-time vehicle dashboard (speed, RPM, fuel)
- ✅ HVAC climate control
- ✅ Reverse camera with auto-activation
- ✅ Multimedia (USB, Bluetooth, Radio)
- ✅ Phone projection ready (CarPlay/Android Auto)
- ✅ Docker containerized deployment
- ✅ CI/CD automated pipeline

---

## 🛠️ Technology Stack

- **Frontend**: Qt 6.5+ with QML
- **Backend**: C++17/20 with gRPC
- **Vehicle Integration**: Eclipse Kuksa (VSS)
- **Containerization**: Docker + Docker Compose
- **Platform**: NVIDIA Jetson Orin (ARM64)
- **Build System**: CMake 3.20+
- **CI/CD**: GitHub Actions

---

## 📊 Project Status

### ✅ Complete (Core Architecture)
- Project structure and build system
- gRPC API definitions (9 services, 60+ messages)
- Modern UI framework with Material Design 3
- Backend server with async gRPC
- Docker containerization
- CI/CD pipeline
- Comprehensive documentation

### ⚠️ Requires Hardware Testing
- Camera integration (V4L2)
- Audio output (ALSA/PulseAudio)
- Bluetooth connectivity
- GPU acceleration
- Performance tuning

### 📅 Planned (Future Development)
- Apple CarPlay implementation
- Android Auto implementation
- Netflix DRM integration
- OTA update system
- Production certification

---

## 🎓 Learning Resources

### Internal Documentation
- [Getting Started Guide](docs/GETTING_STARTED.md) - Setup and basic usage
- [Quick Reference](QUICK_REFERENCE.md) - Commands and tips
- [Implementation Summary](IMPLEMENTATION_SUMMARY.md) - Technical details

### External Resources
- [Qt Documentation](https://doc.qt.io/qt-6/)
- [gRPC C++ Guide](https://grpc.io/docs/languages/cpp/)
- [Eclipse Kuksa](https://github.com/eclipse-kuksa/kuksa-databroker)
- [NVIDIA Jetson](https://developer.nvidia.com/embedded/jetson-orin)
- [Material Design 3](https://m3.material.io/)

---

## 🤝 Contributing

We welcome contributions! To get started:

1. Read the [PROJECT_README.md](PROJECT_README.md)
2. Set up your environment with [docs/GETTING_STARTED.md](docs/GETTING_STARTED.md)
3. Check [IMPLEMENTATION_SUMMARY.md](IMPLEMENTATION_SUMMARY.md) for TODOs
4. Follow the development workflow in [QUICK_REFERENCE.md](QUICK_REFERENCE.md)

---

## 📞 Support

- **Documentation**: See the guides above
- **Issues**: Report bugs and request features on GitHub
- **Questions**: Open a discussion on GitHub

---

## 📄 License

Apache License 2.0 - See LICENSE file for details

---

## 🎉 Let's Get Started!

**New to the project?**
Start with [PROJECT_README.md](PROJECT_README.md)

**Ready to code?**
Jump to [docs/GETTING_STARTED.md](docs/GETTING_STARTED.md)

**Need quick help?**
Check [QUICK_REFERENCE.md](QUICK_REFERENCE.md)

---

**Made with ❤️ for the automotive industry**

*Optimized for NVIDIA Jetson Orin | Ready for the future of mobility*

**Version**: 1.0.0 | **Date**: 2025-10-20 | **Status**: ✅ Core Complete
