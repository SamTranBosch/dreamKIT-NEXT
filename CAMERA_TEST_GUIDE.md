# Camera System End-to-End Testing Guide

**Date**: 2025-10-21
**Status**: System Ready for Testing
**Platform**: NVIDIA Jetson Orin

---

## Current System State

### ✅ Backend (dreamkit-backend-v4l2)
- **Status**: Running and healthy
- **Port**: 50053 → 50051 (internal)
- **Camera HAL**: V4L2 (real hardware)
- **Cameras Detected**:
  - `camera_0` → `/dev/video1`
  - `camera_1` → `/dev/video0`
  - `reverse` → Mock camera (fallback)
- **gRPC Server**: Active and listening on port 50051

**Backend Logs Show**:
```
[INFO] V4L2Camera initialized successfully
[INFO] Found 3 V4L2 cameras
[INFO] gRPC server is now handling requests on 0.0.0.0:50051
```

### ✅ Frontend (dreamkit-frontend-new)
- **Status**: Running and healthy
- **Backend Connection**: `backend:50051` (correctly linked to dreamkit-backend-v4l2)
- **Cameras Found**: 3 cameras (camera_0, camera_1, reverse)
- **UI**: SimpleCameraView loaded successfully
- **Display Mode**: QT_QPA_PLATFORM=offscreen (headless)

**Frontend Logs Show**:
```
qml: SimpleCameraView initialized
qml: Refreshing camera list...
qml: Found 3 cameras
```

### 🎥 Camera Devices
- `/dev/video0` - Accessible in backend container
- `/dev/video1` - Accessible in backend container

---

## System Architecture

```
┌─────────────────┐      gRPC         ┌──────────────────┐
│  Frontend (Qt)  │◄────50051─────────►│  Backend (C++)   │
│                 │                    │                  │
│ SimpleCameraView│                    │  CameraService   │
│ CameraClient    │                    │  gRPC Server     │
│ ImageProvider   │                    │                  │
└─────────────────┘                    └────────┬─────────┘
        │                                       │
        │ frameReceived signal                  │
        │                                       │
        ▼                                       ▼
   QML Image                              V4L2Camera HAL
   (camera://)                                  │
                                                ├─► /dev/video0
                                                └─► /dev/video1
```

---

## Testing Methods

### Method 1: Monitor Logs in Real-Time

```bash
cd /home/sdv-orin/working/dreamKIT-NEXT
./monitor_camera_system.sh
```

This script will:
- Show backend and frontend logs side-by-side
- Filter for camera-related messages
- Highlight frame streaming activity
- Display gRPC communication

**Look for**:
- `[BACKEND]` ConfigureCamera RPC received
- `[BACKEND]` StreamReverseCamera RPC received
- `[BACKEND]` ✓ Frame N: ...
- `[FRONTEND]` Received frame ...

### Method 2: Check Backend Streaming Directly

Since the frontend is running in offscreen mode, it can't receive user input to click "Start Stream". However, we can verify the backend is capable of streaming by checking if it responds to gRPC calls.

**Step 1**: Check if backend is receiving requests
```bash
docker logs dreamkit-backend-v4l2 -f | grep -E "RPC|Stream|Frame"
```

**Step 2**: Check if frontend is attempting to connect
```bash
docker logs dreamkit-frontend-new -f | grep -v "^qt\." | grep -E "camera|stream|frame"
```

### Method 3: Direct gRPC Test (Requires grpcurl with proto files)

If you have the compiled proto files:

```bash
# List cameras
grpcurl -plaintext -proto proto/services.proto \
  localhost:50053 automotive.api.CameraService/GetCameras

# Configure camera
grpcurl -plaintext -proto proto/services.proto \
  -d '{"camera_id":"camera_0","width":640,"height":480,"fps":30,"format":"MJPEG"}' \
  localhost:50053 automotive.api.CameraService/ConfigureCamera

# Start streaming (server-streaming RPC)
grpcurl -plaintext -proto proto/services.proto \
  -d '{"camera_id":"camera_0","quality":"medium"}' \
  localhost:50053 automotive.api.CameraService/StreamReverseCamera
```

### Method 4: Interactive Frontend (Requires Display)

To actually see the camera feed and interact with the UI, you need a display. If you have a monitor connected to the Jetson:

```bash
# Stop the offscreen frontend
docker stop dreamkit-frontend-new

# Run frontend with display
docker run --rm -it --name dreamkit-frontend-display \
  -e DISPLAY=:0 \
  -v /tmp/.X11-unix:/tmp/.X11-unix \
  --link dreamkit-backend-v4l2:backend \
  dreamkit/frontend:camera-test backend:50051
```

Then:
1. Click on a camera from the dropdown
2. Click "Start Stream"
3. You should see video frames from the real camera

---

## Expected Behavior

### When Streaming is Working ✅

**Backend Logs**:
```
[INFO] ConfigureCamera RPC received: camera_0, 640x480@30fps MJPEG
[INFO] Camera configuration successful
[INFO] StreamReverseCamera RPC received: camera_0, quality=medium
[INFO] Started streaming camera: camera_0
[DEBUG] Streaming thread started for camera: camera_0
[INFO] ✓ Frame 1: 640x480 bytes=...
[INFO] ✓ Frame 2: 640x480 bytes=...
[DEBUG] Streamed 30 frames
[DEBUG] Streamed 60 frames
```

**Frontend Logs**:
```
qml: Starting stream for camera: camera_0
Configuring camera: camera_0 640 x 480 @ 30 fps MJPEG
Camera configured successfully
Starting stream for camera: camera_0 quality: medium
Streaming thread started for camera: camera_0
Received frame 1 - Size: ... bytes Resolution: 640 x 480 Format: ...
Received frame 30 - Size: ... bytes
Received frame 60 - Size: ... bytes
```

### Current Issue

The frontend UI is loaded but running in **offscreen mode** (no display), which means:
- ✅ gRPC connection is established
- ✅ Cameras are enumerated successfully
- ❌ **Cannot click UI buttons** to trigger streaming (no input device)
- ❌ **Cannot see video output** (no display)

---

## Solutions to Test End-to-End

### Option A: Enable Display on Jetson

If you have a monitor/HDMI connected:

```bash
# Allow Docker to use X11 display
xhost +local:docker

# Stop offscreen frontend
docker kill dreamkit-frontend-new; docker rm dreamkit-frontend-new

# Run with display
docker run --rm -it --name dreamkit-frontend-test \
  -e DISPLAY=:0 \
  -v /tmp/.X11-unix:/tmp/.X11-unix \
  --link dreamkit-backend-v4l2:backend \
  dreamkit/frontend:camera-test backend:50051
```

### Option B: Programmatic Stream Trigger

Modify the frontend to auto-start streaming on launch:

Edit `frontend/qml/SimpleCameraView.qml`, add to `Component.onCompleted`:

```qml
Component.onCompleted: {
    console.log("SimpleCameraView initialized")
    if (cameraClient) {
        cameraClient.frameReceived.connect(updateFrame)
        refreshCameraList()

        // AUTO-START STREAMING FOR TESTING
        Qt.callLater(function() {
            if (cameraListModel.count > 0) {
                cameraSelector.currentIndex = 0
                startStreaming()  // Auto-start first camera
            }
        })
    }
}
```

Then rebuild the frontend image.

### Option C: Test with Real Physical Setup

**Best for production validation**:

1. Connect HDMI display to Jetson
2. Connect USB mouse/keyboard
3. Stop current containers
4. Run docker-compose with proper display settings:

```yaml
# docker-compose.camera-test.yml
services:
  frontend:
    environment:
      - DISPLAY=:0
    volumes:
      - /tmp/.X11-unix:/tmp/.X11-unix:rw
    devices:
      - /dev/dri
```

```bash
xhost +local:docker
docker-compose -f docker-compose.camera-test.yml up
```

---

## Quick Verification Steps

### 1. Backend Health Check
```bash
docker ps | grep backend
docker logs dreamkit-backend-v4l2 --tail 20
```

**Expected**: Server running, 3 cameras found, listening on port 50051

### 2. Frontend Health Check
```bash
docker ps | grep frontend
docker logs dreamkit-frontend-new --tail 20 | grep -v "^qt\."
```

**Expected**: UI loaded, 3 cameras found, no gRPC errors

### 3. Network Connectivity
```bash
docker exec dreamkit-frontend-new ping -c 3 backend
```

**Expected**: Successful ping responses

### 4. Camera Devices
```bash
docker exec dreamkit-backend-v4l2 ls -la /dev/video*
```

**Expected**: `/dev/video0` and `/dev/video1` visible

### 5. gRPC Port Check
```bash
docker exec dreamkit-backend-v4l2 netstat -tlnp | grep 50051
```

**Expected**: Port 50051 listening

---

## Troubleshooting

### Issue: "No frames received"

**Check**:
1. Is backend receiving StreamReverseCamera RPC?
   - `docker logs dreamkit-backend-v4l2 | grep Stream`
2. Is V4L2 camera actually streaming?
   - `docker logs dreamkit-backend-v4l2 | grep "✓ Frame"`
3. Is frontend receiving frames?
   - `docker logs dreamkit-frontend-new | grep "Received frame"`

### Issue: "Camera configuration failed"

The real V4L2 camera might not support the requested format/resolution.

**Try**:
- Lower resolution: 320x240
- Different format: RAW_RGB instead of MJPEG
- Check camera capabilities: `v4l2-ctl --list-formats-ext -d /dev/video0`

### Issue: "UI shows blank screen"

This is expected with `QT_QPA_PLATFORM=offscreen`. See **Option A** or **Option C** above.

---

## Files Created

- `/home/sdv-orin/working/dreamKIT-NEXT/monitor_camera_system.sh` - Real-time log monitor
- `/home/sdv-orin/working/dreamKIT-NEXT/test_camera_stream.py` - Python gRPC test (needs proto files)
- `/home/sdv-orin/working/dreamKIT-NEXT/CAMERA_TEST_GUIDE.md` - This file

---

## Next Steps

1. **Immediate**: Run `./monitor_camera_system.sh` to see current system activity
2. **Enable Display**: Follow **Option A** to test with real display
3. **Auto-Streaming**: Follow **Option B** for programmatic testing
4. **Production Test**: Follow **Option C** for full validation
5. **Check V4L2**: Verify camera capabilities with `v4l2-ctl`

---

## Success Criteria

✅ **System is working when**:
1. Backend logs show "✓ Frame N" messages continuously
2. Frontend logs show "Received frame N" messages
3. FPS counter in UI shows ~30 FPS (if display enabled)
4. Video frames are visible on screen (if display enabled)
5. No gRPC errors in logs

---

**Status**: Backend and frontend are communicating correctly. The only limitation is the offscreen display mode preventing UI interaction. To see actual video, enable display output.
