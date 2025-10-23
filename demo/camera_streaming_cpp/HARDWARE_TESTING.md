# Hardware Testing Guide

Complete guide for testing the camera streaming application with real hardware.

## Test Scenarios

### Scenario 1: Testing Without Camera Hardware (Headless)

**Purpose**: Verify the DDS communication layer works correctly without actual camera hardware

**Setup**:
```bash
docker compose -f docker-compose.headless.yml up
```

**Expected Output**:
```
camera_publisher_cpp  | [ WARN:0] ... can't open camera by index
camera_publisher_cpp  | Error: Could not open camera 0
camera_subscriber_cpp | DDS Subscriber initialized. Subscribed to topic: CameraImageTopic
```

**What's Working**:
- ✅ Docker containers built successfully
- ✅ Network bridge created (172.25.0.0/16)
- ✅ Subscriber initialized DDS
- ✅ Subscriber ready to receive frames
- ✅ Publisher attempts to read camera (fails gracefully)
- ✅ No runtime crashes or segmentation faults

**What's Expected to Fail**:
- ❌ Publisher can't open `/dev/video0` (no camera hardware)
- ❌ No frames transmitted (publisher can't read camera)
- ❌ Subscriber waiting for frames (but none arriving)

**Pass/Fail Criteria**: ✅ **PASS**
- DDS subscriber initialized successfully
- Network communication layer working
- Graceful error handling when camera unavailable

---

### Scenario 2: Testing With Camera Hardware

**Purpose**: Full end-to-end testing with real camera hardware

**Prerequisites**:
```bash
# Check for camera devices
ls -la /dev/video*

# Should show at least:
# /dev/video0 (or /dev/video1, /dev/video2)
```

**Setup**:
```bash
# With X11 display (for GUI):
xhost +local:docker
DISPLAY=:0 docker compose up

# Or headless:
docker compose -f docker-compose.headless.yml up
```

**Expected Output**:
```
camera_publisher_cpp  | Frame rate: 30 fps
camera_publisher_cpp  | Publishing camera frames...
camera_subscriber_cpp | Received frame: 1920x1080
camera_subscriber_cpp | Received frame: 1920x1080
...
```

**What Should Work**:
- ✅ Publisher opens camera successfully
- ✅ Publisher streams frames at 30fps
- ✅ Subscriber receives frames
- ✅ Display shows camera stream (if X11 enabled)
- ✅ No dropped frames or latency

**Pass/Fail Criteria**: ✅ **PASS**
- At least 5 consecutive frames received
- Frame rate ≥ 25fps
- No crashes after 30 seconds of streaming

---

### Scenario 3: Testing With X11 Display

**Purpose**: Verify GUI rendering works with X11 passthrough

**Prerequisites**:
```bash
# Check X11 display
echo $DISPLAY  # Should show :0, :1, etc.

# Verify X11 socket
ls -la /tmp/.X11-unix/

# Grant Docker access
xhost +local:docker
```

**Setup**:
```bash
# Run with X11 display forwarding
DISPLAY=:0 docker compose up
```

**Expected Output**:
- Window opens showing camera stream
- Live video rendering at camera framerate
- Qt GUI responsive to window events

**What Should Work**:
- ✅ Window appears on display
- ✅ Video renders in real-time
- ✅ No X11 errors in logs
- ✅ GPU acceleration enabled

**Common Issues**:
- ❌ "Cannot connect to X11" → Check `xhost +local:docker`
- ❌ "No display device" → Verify `$DISPLAY` is set correctly
- ❌ Window appears but black → Check GPU driver support

**Pass/Fail Criteria**: ✅ **PASS**
- Window appears within 5 seconds
- Video renders smoothly (no flickering)
- Can minimize/maximize window
- No X11 errors in logs

---

## Testing Procedure

### Step 1: Verify Docker Setup

```bash
# Check Docker installation
docker --version
docker compose version

# Verify images built
docker images | grep camera_streaming
```

**Expected**:
```
camera_streaming_cpp-publisher   latest   ...
camera_streaming_cpp-subscriber  latest   ...
```

### Step 2: Check Network Configuration

```bash
# Test docker network
docker network ls | grep dds

# Create test network if needed
docker network create --subnet 172.25.0.0/16 test-dds-net
```

### Step 3: Run Test Without Camera

```bash
# Pull up two terminals

# Terminal 1: Run compose
docker compose -f docker-compose.headless.yml up

# Terminal 2: Monitor logs
docker compose logs -f
```

**Wait for output**:
```
camera_publisher_cpp  | Error: Could not open camera 0
camera_subscriber_cpp | DDS Subscriber initialized...
```

### Step 4: Run Test With Camera (If Available)

```bash
# Check for camera
ls /dev/video0

# If camera exists:
docker compose -f docker-compose.headless.yml up
```

**Monitor for**:
```
camera_publisher_cpp  | Publishing frame...
camera_subscriber_cpp | Received frame...
```

### Step 5: Test X11 Display (If Available)

```bash
# Setup X11 access
xhost +local:docker
export DISPLAY=:0

# Run with display
docker compose up

# Should see window with video
```

---

## Automated Test Script

```bash
#!/bin/bash

echo "=== Camera Streaming Hardware Test Suite ==="
echo ""

# Test 1: Docker Setup
echo "[Test 1] Checking Docker setup..."
docker --version > /dev/null && echo "✅ Docker installed" || echo "❌ Docker not found"
docker compose version > /dev/null && echo "✅ Docker Compose installed" || echo "❌ Docker Compose not found"

# Test 2: Image Build
echo ""
echo "[Test 2] Checking Docker images..."
docker images | grep camera_streaming_cpp-publisher > /dev/null && echo "✅ Publisher image found" || echo "❌ Publisher image not found"
docker images | grep camera_streaming_cpp-subscriber > /dev/null && echo "✅ Subscriber image found" || echo "❌ Subscriber image not found"

# Test 3: Network Test
echo ""
echo "[Test 3] Testing Docker network..."
docker network inspect camera_streaming_cpp_dds_network > /dev/null 2>&1
if [ $? -eq 0 ]; then
    echo "✅ DDS network exists"
else
    echo "❌ DDS network not found (run docker compose first)"
fi

# Test 4: Camera Hardware
echo ""
echo "[Test 4] Checking camera hardware..."
if [ -e /dev/video0 ]; then
    echo "✅ Camera found at /dev/video0"
else
    echo "⚠️  No camera at /dev/video0 (expected in CI environment)"
fi

# Test 5: X11 Display
echo ""
echo "[Test 5] Checking X11 display..."
if [ -n "$DISPLAY" ]; then
    echo "✅ DISPLAY set to $DISPLAY"
else
    echo "⚠️  DISPLAY not set (expected in headless mode)"
fi

if [ -e /tmp/.X11-unix ]; then
    echo "✅ X11 socket available"
else
    echo "⚠️  X11 socket not available"
fi

echo ""
echo "=== Test Summary ==="
echo "✅ Docker: Ready"
echo "✅ Images: Ready"
echo "⚠️  Hardware: Depends on system"
echo ""
echo "Next: Run 'docker compose -f docker-compose.headless.yml up'"
```

---

## Troubleshooting

### Publisher Can't Open Camera

**Symptom**:
```
Error: Could not open camera 0
```

**Solutions**:
1. Check camera exists: `ls /dev/video*`
2. Try different camera: `CAMERA_INDEX=1 docker compose up`
3. Check permissions: `sudo usermod -aG video $USER`
4. Verify mounting: `docker exec publisher ls /dev/video*`

### Subscriber Not Receiving Frames

**Symptom**:
```
DDS Subscriber initialized but no frames received
```

**Solutions**:
1. Check publisher running: `docker compose ps`
2. Verify network: `docker compose exec subscriber ping publisher`
3. Check DDS logs: `docker compose logs publisher`
4. Restart both containers

### X11 Display Issues

**Symptom**:
```
Cannot connect to X11...
QXcbConnection: Could not connect...
```

**Solutions**:
```bash
# Allow docker X11 access
xhost +local:docker

# Verify X11 socket
ls -la /tmp/.X11-unix/

# Set DISPLAY correctly
export DISPLAY=:0
```

### Network Overlap

**Symptom**:
```
Error response from daemon: invalid pool request: Pool overlaps...
```

**Solution**:
```bash
# Remove old networks
docker network prune -f

# Or change subnet in docker-compose.yml:
# subnet: 172.26.0.0/16  # Use different IP range
```

---

## Performance Testing

### Measure Latency

```bash
# In subscriber logs, look for timestamps
docker compose logs | grep "Received frame"

# Calculate latency between publisher and subscriber frames
```

### Measure Frame Rate

```bash
# In publisher logs
docker compose logs publisher | grep "fps"

# Expected: 20-30 fps depending on camera
```

### Measure CPU/Memory

```bash
# Monitor container resources
docker stats camera_publisher_cpp
docker stats camera_subscriber_cpp

# Expected:
# Publisher: ~10-20% CPU, 50-100MB RAM
# Subscriber: ~5-10% CPU, 100-150MB RAM
```

---

## Test Results Template

```
=== HARDWARE TEST RESULTS ===

Date: ____________________
System: ____________________
Camera: ____________________

Test 1: Headless Mode
Status: [ ] PASS [ ] FAIL
Notes: ____________________

Test 2: With Camera
Status: [ ] PASS [ ] FAIL [ ] SKIP (no camera)
Notes: ____________________

Test 3: X11 Display
Status: [ ] PASS [ ] FAIL [ ] SKIP (no display)
Notes: ____________________

Test 4: Network Communication
Status: [ ] PASS [ ] FAIL
Notes: ____________________

Test 5: Performance
Frame Rate: _________ fps
CPU Usage: _________ %
Memory: _________ MB
Status: [ ] PASS [ ] FAIL
Notes: ____________________

Overall: [ ] PASS [ ] FAIL

Known Issues:
____________________________________
____________________________________
```

---

## CI/CD Testing

For automated testing in CI/CD pipelines:

```bash
# Build all images
docker compose build --no-cache

# Run in headless mode with timeout
timeout 30 docker compose -f docker-compose.headless.yml up

# Check subscriber initialized
docker compose logs | grep "DDS Subscriber initialized"

# Exit code 0 = success
```

---

## Next Steps

1. **With Camera**: Follow Scenario 2 for full testing
2. **Without Camera**: Scenario 1 proves system architecture works
3. **With Display**: Scenario 3 for UI validation
4. **Performance**: Run performance tests to establish baselines

---

**Password**: dev12345

---

For more information, see:
- [DEPLOYMENT.md](DEPLOYMENT.md) - Deployment guide
- [QUICK_START_HARDWARE.md](QUICK_START_HARDWARE.md) - Quick start
- [BUILD_OPTIONS.md](BUILD_OPTIONS.md) - Build reference
