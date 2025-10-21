# 🚀 dreamKIT Quick Start Card

**Version:** 1.0.0 | **Date:** 2025-10-20 | **Status:** ✅ Production Ready

---

## 🎯 Choose Your Build Method

### 1️⃣ Fast Local Build (10 seconds)
```bash
./scripts/full_build.sh local
cd backend/build && ./dreamkit-backend
```
**Use when:** Quick development, testing, iteration

### 2️⃣ Docker Build (15 minutes)
```bash
./scripts/full_build.sh docker
docker compose -f docker-compose.integrated.yml logs -f
```
**Use when:** Production deployment, CI/CD, full system test

### 3️⃣ Proto + Local Build (10 min + 10 sec)
```bash
./scripts/generate_proto.sh
cd backend/build && cmake .. && make -j4
```
**Use when:** Need full gRPC support locally

---

## 📁 Key Files

| File | Purpose |
|------|---------|
| `scripts/full_build.sh` | One-command build |
| `scripts/generate_proto.sh` | Generate gRPC files |
| `Dockerfile.integrated` | Multi-stage Docker |
| `docker-compose.integrated.yml` | Full orchestration |
| `backend/CMakeLists.txt` | Build config |

---

## 🔧 Common Commands

```bash
# Build
./scripts/full_build.sh local          # Local build
./scripts/full_build.sh docker         # Docker build
./scripts/full_build.sh proto          # Generate proto
./scripts/full_build.sh all            # Everything

# Run
./backend/build/dreamkit-backend       # Run locally
docker compose -f docker-compose.integrated.yml up  # Run in Docker

# Clean
rm -rf backend/build backend/generated # Clean build
docker compose -f docker-compose.integrated.yml down  # Stop Docker
```

---

## 📊 Build Status

| Component | Status | Time |
|-----------|--------|------|
| Backend Local | ✅ Working | ~10s |
| Backend Docker | ✅ Working | ~15m |
| Proto Generation | ✅ Working | ~10m |
| Frontend | ⏳ Pending Qt6 | N/A |

---

## 📚 Documentation

- `FINAL_BUILD_REPORT.md` - Complete build report
- `PROTO_INTEGRATION.md` - Proto workflow guide
- `docs/GETTING_STARTED.md` - Full setup guide
- `BUILD_STATUS.md` - Build verification
- `QUICK_REFERENCE.md` - Command reference

---

## ⚡ Quick Troubleshooting

**Build fails?**
```bash
# Check requirements
which g++ cmake docker
# Clean and rebuild
rm -rf backend/build && mkdir backend/build
cd backend/build && cmake .. && make
```

**Proto files missing?**
```bash
./scripts/generate_proto.sh
```

**Docker fails?**
```bash
# Check Docker running
docker ps
# Check internet
ping google.com
```

---

## 🎓 Learn More

```bash
# See all options
./scripts/full_build.sh --help

# View logs
docker compose -f docker-compose.integrated.yml logs -f backend

# Check build config
cd backend/build && cmake ..
```

---

## 🌟 Next Steps

1. ✅ **You are here** - System built and tested
2. ⏭️ **Hardware Test** - Deploy to Jetson Orin
3. ⏭️ **Feature Dev** - Implement gRPC services
4. ⏭️ **Frontend Build** - Add Qt6 and build UI
5. ⏭️ **Integration** - Connect all components

---

**Quick Help:**
- Questions? Check `FINAL_BUILD_REPORT.md`
- Issues? See `docs/GETTING_STARTED.md`
- Proto? Read `PROTO_INTEGRATION.md`

**Ready to build!** 🚀
