# Quick Reference - Docker Build Commands

## 🚀 Get Started (30 seconds)

```bash
./docker_compose_helper.sh build     # Build all images
./docker_compose_helper.sh up        # Start services
./docker_compose_helper.sh logs -f   # View logs
./docker_compose_helper.sh down      # Stop services
```

## 📋 All Commands

### Build Images

```bash
# Easy - Helper Script
./docker_compose_helper.sh build

# Advanced - Full Control
./build_docker.sh                    # Build all
./build_docker.sh --base             # Base only
./build_docker.sh -p -s              # Apps only (no base)
./build_docker.sh --skip-base -p -s  # Rebuild apps faster
./build_docker.sh --no-cache         # Force clean rebuild
./build_docker.sh --dry-run          # Preview what would happen

# Manual
docker compose build
docker compose build --no-cache
```

### Start Services

```bash
# Easy
./docker_compose_helper.sh up        # Start (foreground)

# Manual
docker compose up                    # Foreground
docker compose up -d                 # Background
```

### Monitor Logs

```bash
# Easy
./docker_compose_helper.sh logs      # All logs
./docker_compose_helper.sh logs -f   # Follow all
./docker_compose_helper.sh logs-pub  # Publisher only
./docker_compose_helper.sh logs-sub  # Subscriber only

# Manual
docker compose logs
docker compose logs -f
docker compose logs publisher
```

### Check Status

```bash
# Easy
./docker_compose_helper.sh status    # See running containers

# Manual
docker compose ps
docker ps | grep camera
```

### Stop Services

```bash
# Easy
./docker_compose_helper.sh down      # Stop & remove containers

# Manual
docker compose down                  # Stop & remove
docker compose stop                  # Stop only
```

### Testing

```bash
# Automated test (10 seconds)
./docker_compose_helper.sh test

# Manual test
docker compose up -d
sleep 10
docker compose logs
docker compose down
```

### Interactive Shell Access

```bash
# Get shell in running container
./docker_compose_helper.sh bash-pub  # Publisher shell
./docker_compose_helper.sh bash-sub  # Subscriber shell

# Manual
docker compose exec publisher /bin/bash
docker compose exec subscriber /bin/bash
```

### Cleanup

```bash
# Easy - Remove everything
./docker_compose_helper.sh clean     # Complete cleanup

# Manual
docker compose down -v               # Stop & remove volumes
docker rmi camera-publisher:latest   # Remove images
docker rmi camera-subscriber:latest
```

### Registry / Deployment

```bash
# Advanced - Push to Docker Hub
./build_docker.sh --registry docker.io/myuser --push

# Or specific registry
./build_docker.sh --registry myregistry.azurecr.io --push
```

## 🔧 Common Workflows

### First Build
```bash
./docker_compose_helper.sh build
./docker_compose_helper.sh up
```

### Development (Fast Iteration)
```bash
# Initial build (once)
./build_docker.sh

# Iterate - rebuild apps only
./build_docker.sh --skip-base -p -s
docker compose up
```

### Testing
```bash
./docker_compose_helper.sh test     # Quick 10-sec test
```

### Debugging
```bash
./docker_compose_helper.sh status   # Check containers
./docker_compose_helper.sh logs -f  # Watch logs
./docker_compose_helper.sh bash-pub # Shell into container
```

### Fresh Build (Remove Cache)
```bash
./build_docker.sh --no-cache
```

### Full Reset
```bash
./docker_compose_helper.sh clean    # Remove everything
./docker_compose_helper.sh build    # Start fresh
./docker_compose_helper.sh up
```

## ⏱️ Build Times

| Operation | Time |
|-----------|------|
| Full build (first time) | 20-25 min |
| Full build (cached) | 1-2 min |
| Apps only (skip base) | 5-7 min |
| Automated test | 15-20 min |
| View logs | <1 sec |
| Start/stop | 2-5 sec |

## 🆘 Troubleshooting

### Containers won't start
```bash
./docker_compose_helper.sh status
./docker_compose_helper.sh logs
```

### Can't build
```bash
./build_docker.sh --dry-run  # Check what's wrong
./build_docker.sh --base     # Build base first
```

### DDS not communicating
```bash
./docker_compose_helper.sh logs-pub
./docker_compose_helper.sh logs-sub
./docker_compose_helper.sh bash-pub  # Debug inside
```

### Need clean slate
```bash
./docker_compose_helper.sh clean
./docker_compose_helper.sh build
```

## 📖 Documentation

- **DOCKER_BUILD_GUIDE.md** - Complete guide with examples
- **BUILD_SCRIPTS_COMPARISON.md** - Feature comparison & recommendations
- **README.md** - Project overview

## 🎯 Cheat Sheet

| Goal | Command |
|------|---------|
| Build & run | `./docker_compose_helper.sh build && ./docker_compose_helper.sh up` |
| Watch logs | `./docker_compose_helper.sh logs -f` |
| Stop everything | `./docker_compose_helper.sh down` |
| Quick test | `./docker_compose_helper.sh test` |
| Full reset | `./docker_compose_helper.sh clean && ./docker_compose_helper.sh build` |
| Debug container | `./docker_compose_helper.sh bash-pub` |
| Check status | `./docker_compose_helper.sh status` |
| Rebuild (no cache) | `./build_docker.sh --no-cache` |

## 💡 Tips

1. **Most operations are in `docker_compose_helper.sh`** - Start there
2. **Use `--skip-base`** to speed up rebuilds during development
3. **Use `logs -f`** to monitor what's happening
4. **Use `--dry-run`** to preview before building
5. **Use `clean`** when things get weird
6. **Use `bash-*`** to debug inside containers

## ✅ Pre-flight Check

```bash
# Verify Docker is running
docker ps

# Check required files
ls Dockerfile.* CMakeLists.txt build_docker.sh docker_compose_helper.sh

# Try dry run
./build_docker.sh --dry-run

# You're ready!
./docker_compose_helper.sh build
```

---

**Need more help?** See DOCKER_BUILD_GUIDE.md for detailed documentation.
