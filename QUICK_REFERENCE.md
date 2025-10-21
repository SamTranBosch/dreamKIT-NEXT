# dreamKIT-NEXT Quick Reference Guide

## 📁 Project Statistics
- **Total Files**: 50+ files created
- **Lines of Code**: 3,445+ lines (excluding documentation)
- **Languages**: C++, QML, Proto, YAML, Shell, Markdown
- **Containers**: 2 main services + 1 VSS server + 2 optional monitoring

---

## 🚀 Quick Commands

### Build & Run
```bash
# Build all services
docker compose build

# Start system
docker compose up -d

# View logs
docker compose logs -f backend
docker compose logs -f frontend

# Stop system
docker compose down
```

### Development
```bash
# Build locally with script
./scripts/build.sh

# Build debug version
./scripts/build.sh --debug

# Build backend only
./scripts/build.sh --backend-only

# Clean build
./scripts/build.sh --clean
```

### Testing
```bash
# Run all tests
docker compose exec backend ctest
docker compose exec frontend ctest

# Integration tests
./scripts/run_integration_tests.sh
```

---

## 📂 Key File Locations

### Configuration
| File | Purpose |
|------|---------|
| `backend/config/server_config.yaml` | Backend configuration |
| `docker-compose.yml` | Service orchestration |
| `.env` | Environment variables |

### Source Code
| Path | Content |
|------|---------|
| `backend/src/main.cpp` | Backend entry point |
| `frontend/src/main.cpp` | Frontend entry point |
| `proto/services.proto` | API definitions |

### UI Components
| Path | Purpose |
|------|---------|
| `frontend/qml/main.qml` | Main application window |
| `frontend/qml/theme/Theme.qml` | Design system |
| `frontend/qml/screens/Dashboard.qml` | Main dashboard |
| `frontend/qml/components/GlassCard.qml` | Glassmorphism component |

### Documentation
| File | Content |
|------|---------|
| `PROJECT_README.md` | Project overview |
| `REQUIREMENTS_DETAILED.md` | Full requirements |
| `docs/GETTING_STARTED.md` | Setup guide |
| `IMPLEMENTATION_SUMMARY.md` | Implementation details |

---

## 🔧 Configuration Quick Reference

### Backend Port
- **gRPC**: `50051`
- **Health**: Check via `grpc_health_probe -addr=localhost:50051`

### Frontend
- **Display**: Connected touchscreen (EGLFS)
- **Backend Address**: `backend:50051` (Docker network)

### Kuksa Databroker
- **Port**: `55555`
- **Network**: `172.20.0.30`

### Monitoring (Optional)
- **Prometheus**: `http://localhost:9090`
- **Grafana**: `http://localhost:3000` (admin/dev12345)

---

## 🎨 UI Theme Colors (Dark Mode)

```javascript
Primary:        #6750A4  // Purple
Secondary:      #625B71  // Gray-purple
Accent:         #7D5260  // Mauve
Background:     #1C1B1F  // Dark gray
Surface:        #1C1B1F  // Dark gray
Success:        #4CAF50  // Green
Warning:        #FF9800  // Orange
Error:          #F44336  // Red
```

---

## 🏗️ Architecture Components

### Backend Services
1. **FeatureService** - Feature management
2. **CameraService** - Video streaming
3. **VehicleDataService** - VSS signals & HVAC
4. **MultimediaService** - Media playback
5. **BluetoothService** - BT connectivity
6. **RadioService** - FM/AM tuner
7. **ProjectionService** - CarPlay/Android Auto
8. **StreamingService** - YouTube/Netflix
9. **SystemService** - Health & monitoring

### Frontend Screens
1. **Dashboard** - Feature launcher
2. **VehicleView3D** - 3D car model
3. **HVACScreen** - Climate control
4. **MultimediaScreen** - Media player
5. **CameraView** - Reverse camera
6. **ProjectionScreen** - Phone projection
7. **SettingsScreen** - System settings

---

## 🐛 Common Issues & Solutions

### Issue: Container build fails
```bash
# Clear Docker cache
docker system prune -a

# Rebuild from scratch
docker compose build --no-cache
```

### Issue: Frontend not displaying
```bash
# Check display
echo $DISPLAY
xhost +local:docker

# Restart with logs
docker compose restart frontend
docker compose logs -f frontend
```

### Issue: Backend cannot connect to Kuksa
```bash
# Check Kuksa is running
docker compose ps kuksa-databroker

# Check network
docker network inspect dreamkit_ivi-network

# Restart Kuksa
docker compose restart kuksa-databroker
```

### Issue: Permission denied for hardware
```bash
# Add user to required groups
sudo usermod -aG video,audio,bluetooth $USER

# Restart session
newgrp docker
```

---

## 📊 Performance Targets

| Metric | Target | Check Method |
|--------|--------|--------------|
| UI FPS | 60 | QML FPS overlay |
| Camera Latency | <150ms | Timestamp comparison |
| gRPC Latency | <10ms | Interceptor timing |
| Boot Time | <5s | systemd-analyze |
| Memory (BE) | <256MB | docker stats |
| Memory (FE) | <512MB | docker stats |

---

## 🔐 Security Checklist

- [ ] Enable TLS in production (`server.tls.enabled: true`)
- [ ] Use non-root containers (✅ already configured)
- [ ] Run security scan: `docker compose exec backend trivy`
- [ ] Update dependencies regularly
- [ ] Restrict network exposure in production
- [ ] Use secrets management for API keys

---

## 📝 Development Workflow

1. **Make Changes**
   - Backend: Edit `backend/src/`
   - Frontend: Edit `frontend/src/` or `frontend/qml/`
   - API: Edit `proto/services.proto`

2. **Format Code**
   ```bash
   find backend/src -name "*.cpp" -o -name "*.h" | xargs clang-format -i
   ```

3. **Rebuild**
   ```bash
   docker compose build [backend|frontend]
   docker compose up -d
   ```

4. **Test**
   ```bash
   docker compose exec backend ctest
   ```

5. **Commit**
   ```bash
   git add .
   git commit -m "feat: add new feature"
   git push
   ```

---

## 🎯 Next Steps

### Immediate (This Week)
- [ ] Test on physical Jetson Orin device
- [ ] Connect real camera and verify latency
- [ ] Test audio output
- [ ] Verify Bluetooth pairing

### Short-term (Next 2 Weeks)
- [ ] Implement remaining gRPC service methods
- [ ] Complete QML screen implementations
- [ ] Add unit tests (target >80% coverage)
- [ ] Performance tuning

### Medium-term (Next Month)
- [ ] CarPlay integration (requires MFi enrollment)
- [ ] Android Auto integration
- [ ] DRM setup for Netflix
- [ ] OTA update mechanism

---

## 📞 Support & Resources

- **Project Docs**: `docs/` directory
- **Getting Started**: `docs/GETTING_STARTED.md`
- **Full Requirements**: `REQUIREMENTS_DETAILED.md`
- **Implementation Notes**: `IMPLEMENTATION_SUMMARY.md`

### External Resources
- **Qt Documentation**: https://doc.qt.io/qt-6/
- **gRPC C++ Guide**: https://grpc.io/docs/languages/cpp/
- **Eclipse Kuksa**: https://github.com/eclipse-kuksa/kuksa-databroker
- **NVIDIA Jetson**: https://developer.nvidia.com/embedded/jetson-orin

---

## 💡 Tips & Tricks

### Speed up builds
```bash
# Use build cache
export DOCKER_BUILDKIT=1
export COMPOSE_DOCKER_CLI_BUILD=1

# Parallel builds
docker compose build --parallel
```

### Debug mode
```bash
# Enable debug logging
# Edit backend/config/server_config.yaml
system:
  log_level: "debug"

# Restart
docker compose restart backend
```

### Monitor resource usage
```bash
# Real-time stats
docker stats

# On Jetson Orin
tegrastats
jtop
```

### Quick restart
```bash
# Restart single service
docker compose restart backend

# Restart all
docker compose restart

# Full rebuild and restart
docker compose up -d --build
```

---

**Last Updated**: 2025-10-20
**Version**: 1.0.0
**Status**: ✅ Ready for hardware testing
