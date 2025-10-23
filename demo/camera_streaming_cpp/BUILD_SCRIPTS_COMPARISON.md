# Build Scripts Comparison & Usage Guide

## Available Build Scripts

| Script | Size | Purpose | Use Case |
|--------|------|---------|----------|
| **build.sh** | 491 B | Local build (non-Docker) | Development on local machine |
| **build_base.sh** | 706 B | Build CycloneDDS base Docker image | One-time Docker setup |
| **build_docker.sh** | 11 KB | Advanced Docker build with full control | Fine-grained build control |
| **docker_compose_helper.sh** | 8.5 KB | Simplified Docker Compose operations | Day-to-day operations |
| **test_system.sh** | 3.3 KB | Automated system testing | CI/CD and validation |

## Script Capabilities Matrix

### build_docker.sh (Comprehensive Build Script)

| Feature | Supported | Notes |
|---------|-----------|-------|
| Build all images | ✅ | Default behavior |
| Build individual images | ✅ | --base, --publisher, --subscriber |
| Skip base rebuild | ✅ | --skip-base flag |
| Dependency checking | ✅ | Validates Docker, files, directories |
| Error handling | ✅ | Stops on first error with clear messages |
| Colored output | ✅ | Easy to read progress |
| No-cache build | ✅ | --no-cache flag |
| Dry-run mode | ✅ | --dry-run shows what would be built |
| Registry push | ✅ | --push and --registry flags |
| Multiple registries | ✅ | Can push to different registries |
| Build progress | ✅ | Shows each step clearly |
| Final summary | ✅ | Reports what was built |

**Best for**: Building images independently, automation, CI/CD pipelines, controlled deployments

### docker_compose_helper.sh (Service Management)

| Feature | Supported | Notes |
|---------|-----------|-------|
| Build images | ✅ | Wrapper around docker compose |
| Start services | ✅ | up command |
| Stop services | ✅ | down command |
| Restart services | ✅ | restart command |
| View logs | ✅ | Follow mode (-f), line limit (-n) |
| Service status | ✅ | Shows running containers |
| Automated testing | ✅ | 10-second test run with cleanup |
| Interactive shell | ✅ | bash-pub and bash-sub |
| Cleanup | ✅ | Removes containers, networks, volumes |
| Color output | ✅ | Easy to read output |
| Help documentation | ✅ | Built-in usage guide |

**Best for**: Daily operations, monitoring, testing, development workflow

### Manual Docker Commands

| Command | Syntax | Use Case |
|---------|--------|----------|
| Build | `docker compose build` | Quick build |
| Build (no cache) | `docker compose build --no-cache` | Force rebuild |
| Start | `docker compose up` | Run services |
| Start (detached) | `docker compose up -d` | Background run |
| Stop | `docker compose down` | Stop and remove |
| Logs | `docker compose logs` | View logs |
| Follow logs | `docker compose logs -f` | Monitor logs |

**Best for**: Simple use cases, direct Docker control

## Quick Start Scenarios

### Scenario 1: First-Time Build

**Recommended: docker_compose_helper.sh**

```bash
chmod +x docker_compose_helper.sh
./docker_compose_helper.sh build      # Build all images (15-25 min)
./docker_compose_helper.sh up         # Start services
./docker_compose_helper.sh logs -f    # Monitor logs
```

### Scenario 2: Development Workflow

**Recommended: build_docker.sh with skip-base**

```bash
# Initial setup (one-time)
./build_docker.sh

# During development (faster rebuilds)
./build_docker.sh --skip-base -p -s   # Rebuild only apps (5-10 min)
docker compose down
docker compose up                     # Run new images
```

### Scenario 3: CI/CD Pipeline

**Recommended: build_docker.sh with full control**

```bash
#!/bin/bash
./build_docker.sh --no-cache          # Force clean build
docker compose build                  # Also build with compose
./docker_compose_helper.sh test       # Run tests
./build_docker.sh --skip-base --push --registry myregistry
```

### Scenario 4: Quick Testing

**Recommended: docker_compose_helper.sh**

```bash
./docker_compose_helper.sh test       # 10-second automated test
```

### Scenario 5: Production Deployment

**Recommended: build_docker.sh with registry push**

```bash
./build_docker.sh --registry docker.io/mycompany --push
# Or use docker-compose in production environment
docker compose -f docker-compose.prod.yml up -d
```

## Feature Comparison Table

```
                           build.sh  build_base.sh  build_docker.sh  docker_compose_helper.sh  Manual Commands
─────────────────────────────────────────────────────────────────────────────────────────────────────────────────
Local build                   ✅           ❌              ❌                    ❌                    ❌
Docker base image             ❌           ✅              ✅                    ✅                    ✅
Build publisher/subscriber    ❌           ❌              ✅                    ✅                    ✅
Dependency checking           ❌           ❌              ✅                    ❌                    ❌
Automated testing             ❌           ❌              ❌                    ✅                    ❌
Interactive access            ❌           ❌              ❌                    ✅                    ❌
Service management            ❌           ❌              ❌                    ✅                    ✅
Registry push                 ❌           ❌              ✅                    ❌                    ❌
Dry-run mode                  ❌           ❌              ✅                    ❌                    ❌
Skip base rebuild             ❌           ❌              ✅                    ❌                    ❌
No-cache option               ❌           ❌              ✅                    ❌                    ✅
Colored output                ❌           ✅              ✅                    ✅                    ❌
Help documentation            ❌           ❌              ✅                    ✅                    ✅
```

## Recommended Command Sequences

### For First-Time Users

```bash
# Step 1: Build
./docker_compose_helper.sh build

# Step 2: Run
./docker_compose_helper.sh up

# Step 3: Monitor (in another terminal)
./docker_compose_helper.sh logs -f

# Step 4: Stop
./docker_compose_helper.sh down
```

### For Advanced Users

```bash
# Initial setup with full control
./build_docker.sh --base              # Build base (once)
./build_docker.sh -p -s               # Build apps
docker compose up -d                  # Run background

# Check status
docker compose ps
docker compose logs -f

# Iterate during development
./build_docker.sh --skip-base -p      # Rebuild publisher only
docker compose up -d --build          # Restart with new image
docker compose logs -f publisher      # Monitor

# Cleanup
docker compose down
```

### For CI/CD Automation

```bash
#!/bin/bash
set -e

# Build with full validation
./build_docker.sh --no-cache

# Run automated test
./docker_compose_helper.sh test

# Push to registry
./build_docker.sh --skip-base --registry $REGISTRY --push

# Notify or trigger deployment
curl -X POST $WEBHOOK_URL
```

## Performance Comparison

| Task | Tool | Time |
|------|------|------|
| Build all (fresh) | build_docker.sh | ~20-25 min |
| Build all (fresh) | docker compose build | ~20-25 min |
| Rebuild apps (skip base) | build_docker.sh | ~5-7 min |
| Run test | docker_compose_helper.sh test | ~15-20 min |
| View logs | docker_compose_helper.sh | <1 sec |
| Check status | docker_compose_helper.sh status | <1 sec |

## Error Recovery

| Error | Resolution Tool |
|-------|-----------------|
| Missing dependencies | `build_docker.sh --dry-run` |
| Base image not found | `build_docker.sh --base` |
| Build stuck/slow | `./build_docker.sh --no-cache` |
| Container won't start | `docker_compose_helper.sh status` |
| DDS not communicating | `docker_compose_helper.sh logs-pub/logs-sub` |
| Need to debug | `docker_compose_helper.sh bash-pub/bash-sub` |

## Migration from Existing Scripts

### From manual docker compose commands

Instead of:
```bash
docker compose build
docker compose up
docker compose logs
docker compose down
```

Use:
```bash
./docker_compose_helper.sh build
./docker_compose_helper.sh up
./docker_compose_helper.sh logs -f
./docker_compose_helper.sh down
```

### From build_base.sh

Instead of:
```bash
./build_base.sh
docker compose build
docker compose up
```

Use:
```bash
./build_docker.sh
docker compose up
# Or use helper:
./docker_compose_helper.sh build
./docker_compose_helper.sh up
```

## Best Practices

1. **Use helper script for daily work**: `docker_compose_helper.sh` is simpler and covers most use cases
2. **Use build script for CI/CD**: `build_docker.sh` provides fine-grained control and validation
3. **Skip base rebuild when possible**: Use `--skip-base` to speed up iteration
4. **Test with dry-run first**: `--dry-run` shows what would be built without building
5. **Use logs feature extensively**: Monitor with `logs -f` to see what's happening
6. **Interactive debugging**: Use `bash-pub` and `bash-sub` for container inspection

## Troubleshooting Quick Links

- **Build fails**: Run `./build_docker.sh --dry-run` to check dependencies
- **Services won't start**: Check with `./docker_compose_helper.sh status`
- **DDS issues**: View logs with `./docker_compose_helper.sh logs-pub/logs-sub`
- **Container access**: Use `./docker_compose_helper.sh bash-pub/bash-sub`
- **Complete cleanup**: Run `./docker_compose_helper.sh clean`

## Conclusion

- **Easiest**: `docker_compose_helper.sh` for daily operations
- **Most Control**: `build_docker.sh` for builds and CI/CD
- **Manual**: Docker commands for complete flexibility
- **Testing**: `test_system.sh` for validation
- **Local Dev**: `build.sh` for native compilation

Choose based on your workflow and experience level!
