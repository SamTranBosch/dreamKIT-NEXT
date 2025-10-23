# C++ DDS Camera Streaming - Complete Index

## 📍 Start Here

**New to this project?** → Read in this order:
1. [`QUICK_REFERENCE.md`](QUICK_REFERENCE.md) (5 min) - Quick commands
2. [`BUILD_SUMMARY.md`](BUILD_SUMMARY.md) (10 min) - Overview of what's new
3. [`README.md`](README.md) (10 min) - Project overview
4. Start building: `./docker_compose_helper.sh build`

---

## 📚 Documentation

### Quick Navigation

| Document | Purpose | Read Time |
|----------|---------|-----------|
| **QUICK_REFERENCE.md** | Command cheat sheet | 5 min |
| **BUILD_SUMMARY.md** | Overview of new scripts | 10 min |
| **README.md** | Project overview | 10 min |
| **DOCKER_BUILD_GUIDE.md** | Complete build guide | 20 min |
| **BUILD_SCRIPTS_COMPARISON.md** | Script comparison & workflows | 15 min |
| **GETTING_STARTED.md** | Quick start guide | 5 min |

---

## 🛠️ Build Scripts

### Easy to Use

```bash
./docker_compose_helper.sh [COMMAND]

# Common commands
./docker_compose_helper.sh build      # Build images
./docker_compose_helper.sh up         # Start services
./docker_compose_helper.sh logs -f    # Monitor logs
./docker_compose_helper.sh status     # Check status
./docker_compose_helper.sh test       # Run tests (10 sec)
./docker_compose_helper.sh bash-pub   # Shell into publisher
./docker_compose_helper.sh clean      # Cleanup everything
```

### Advanced Control

```bash
./build_docker.sh [OPTIONS]

# Build options
./build_docker.sh                    # Build everything
./build_docker.sh --base             # Build base only
./build_docker.sh --skip-base -p -s  # Fast rebuild (apps only)
./build_docker.sh --dry-run          # Preview what would happen
./build_docker.sh --no-cache         # Force clean rebuild
./build_docker.sh --push --registry X # Push to registry
```

### Manual Docker

```bash
docker compose [COMMAND]

docker compose build                 # Build
docker compose up                    # Start
docker compose up -d                 # Start (background)
docker compose logs -f               # Monitor logs
docker compose down                  # Stop & cleanup
```

---

## 🎯 Common Tasks

### First Build (20-25 minutes)
```bash
./docker_compose_helper.sh build
./docker_compose_helper.sh up
./docker_compose_helper.sh logs -f
```

### Quick Test (10 seconds)
```bash
./docker_compose_helper.sh test
```

### Fast Iteration (5-7 minutes per rebuild)
```bash
./build_docker.sh --skip-base -p -s
docker compose up
```

### Debug Container
```bash
./docker_compose_helper.sh bash-pub
./docker_compose_helper.sh bash-sub
```

### View Logs
```bash
./docker_compose_helper.sh logs -f        # All logs
./docker_compose_helper.sh logs-pub -f    # Publisher only
./docker_compose_helper.sh logs-sub -f    # Subscriber only
```

### Production Deploy
```bash
./build_docker.sh --registry docker.io/company --push
# Then use images in production
```

---

## 📊 Project Structure

```
camera_streaming_cpp/
├── Build & Deploy
│   ├── build.sh                    Local build
│   ├── build_base.sh               Base Docker image
│   ├── build_docker.sh ⭐          Advanced Docker build
│   ├── docker_compose_helper.sh ⭐ Service management
│   ├── test_system.sh              Automated testing
│   └── docker-compose.yml          Docker Compose config
│
├── Source Code
│   ├── CMakeLists.txt
│   ├── idl/CameraImage.idl
│   ├── publisher/camera_publisher.cpp
│   └── subscriber/
│       ├── camera_subscriber.cpp
│       ├── camera_subscriber_qml.cpp
│       └── main.qml
│
├── Docker Images
│   ├── Dockerfile.cyclonedds-base
│   ├── Dockerfile.publisher
│   └── Dockerfile.subscriber
│
└── Documentation
    ├── INDEX.md ⭐              This file
    ├── QUICK_REFERENCE.md ⭐    Quick commands
    ├── BUILD_SUMMARY.md ⭐      What's new
    ├── DOCKER_BUILD_GUIDE.md ⭐ Complete guide
    ├── BUILD_SCRIPTS_COMPARISON.md ⭐ Comparison
    ├── README.md               Overview
    └── GETTING_STARTED.md      Quick start

⭐ = Recently created/updated
```

---

## ⚡ Quick Commands

```bash
# Build
./docker_compose_helper.sh build        # Easy
./build_docker.sh                       # Advanced

# Run
./docker_compose_helper.sh up           # Easy
docker compose up                       # Manual

# Monitor
./docker_compose_helper.sh logs -f      # Easy
docker compose logs -f                  # Manual

# Stop
./docker_compose_helper.sh down         # Easy
docker compose down                     # Manual

# Test
./docker_compose_helper.sh test         # Quick test
./test_system.sh                        # Full test

# Debug
./docker_compose_helper.sh bash-pub     # Publisher shell
./docker_compose_helper.sh bash-sub     # Subscriber shell

# Clean
./docker_compose_helper.sh clean        # Everything
```

---

## 🚀 Getting Started (2 minutes)

```bash
# 1. Build (15-25 minutes first time)
./docker_compose_helper.sh build

# 2. Start (< 1 minute)
./docker_compose_helper.sh up

# 3. Monitor (real-time)
./docker_compose_helper.sh logs -f

# 4. Enjoy! Camera streaming via DDS 🎥

# 5. Stop (< 1 minute)
./docker_compose_helper.sh down
```

---

## 📖 Documentation Quick Links

### For Beginners
- Start: `QUICK_REFERENCE.md`
- Then: `README.md`
- Finally: `DOCKER_BUILD_GUIDE.md`

### For Experienced Users
- Check: `BUILD_SCRIPTS_COMPARISON.md`
- Reference: `QUICK_REFERENCE.md`
- Deep dive: `DOCKER_BUILD_GUIDE.md`

### For Troubleshooting
- Quick fix: `QUICK_REFERENCE.md` (Troubleshooting section)
- Detailed: `DOCKER_BUILD_GUIDE.md` (Troubleshooting section)
- Comparison: `BUILD_SCRIPTS_COMPARISON.md` (Error Recovery)

---

## 🔍 Features at a Glance

### build_docker.sh
- ✅ Build individual or all images
- ✅ Dependency checking
- ✅ Error handling
- ✅ Registry push
- ✅ Dry-run mode
- ✅ Skip base rebuild
- ✅ No-cache option
- ✅ Colored output

### docker_compose_helper.sh
- ✅ Service management
- ✅ Logging
- ✅ Automated testing
- ✅ Shell access
- ✅ Status monitoring
- ✅ Cleanup utilities
- ✅ Help documentation
- ✅ Easy to use

---

## ⏱️ Build Times

| Operation | Time | Command |
|-----------|------|---------|
| First build | 20-25 min | `./build_docker.sh` |
| Apps rebuild | 5-7 min | `./build_docker.sh --skip-base -p -s` |
| Cached rebuild | 1-2 min | Any tool |
| Quick test | 10 sec | `./docker_compose_helper.sh test` |
| Logs view | <1 sec | `./docker_compose_helper.sh logs` |

---

## ✅ Pre-flight Checklist

Before running, verify:

```bash
# Docker installed
docker --version

# Docker running
docker ps

# Docker Compose available
docker compose version

# Scripts executable
ls -l build_docker.sh docker_compose_helper.sh

# Camera available (if needed)
ls -l /dev/video0

# You're ready!
./build_docker.sh --dry-run
```

---

## 💡 Pro Tips

1. **Use `docker_compose_helper.sh` for daily work** - Easy and intuitive
2. **Use `build_docker.sh` for CI/CD** - Full control and validation
3. **Skip base with `--skip-base`** - Much faster iteration
4. **Monitor with `logs -f`** - See everything happening
5. **Debug with `bash-pub/bash-sub`** - Get into containers
6. **Test with `test` command** - Quick validation
7. **Clean with `clean`** - Fresh start when needed

---

## 🎓 Learning Path

1. **5 minutes**: Read `QUICK_REFERENCE.md`
2. **10 minutes**: Read `BUILD_SUMMARY.md`
3. **10 minutes**: Run first build
4. **20 minutes**: Read `DOCKER_BUILD_GUIDE.md`
5. **15 minutes**: Read `BUILD_SCRIPTS_COMPARISON.md`
6. **Ongoing**: Reference documentation as needed

---

## 📞 Need Help?

1. **Quick answer?** → `QUICK_REFERENCE.md`
2. **Build help?** → `DOCKER_BUILD_GUIDE.md`
3. **Script comparison?** → `BUILD_SCRIPTS_COMPARISON.md`
4. **Error?** → Check logs with `docker_compose_helper.sh logs -f`
5. **Debug?** → Use `docker_compose_helper.sh bash-pub` or `bash-sub`

---

## 🎉 Ready?

```bash
./docker_compose_helper.sh build
./docker_compose_helper.sh up
./docker_compose_helper.sh logs -f
```

Enjoy your camera streaming! 🎥

---

**Last Updated:** October 2025
**Status:** ✅ Production Ready
**Version:** 1.0
