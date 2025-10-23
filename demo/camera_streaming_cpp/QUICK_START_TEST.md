# Quick Start - Testing with Synthetic Video

## TL;DR - Get It Running in 3 Steps

### Step 1: Generate test video
```bash
cd /home/developer/workspace/dreamKIT-NEXT/demo/camera_streaming_cpp
./generate_test_video.sh test_video.mp4
```

### Step 2: Build and run
```bash
docker compose -f docker-compose.test.yml build
docker compose -f docker-compose.test.yml up
```

### Step 3: Verify output
You should see:
- Publisher: `Opened video file: /app/test_video.mp4` and `Published X frames`
- Subscriber: `DDS Subscriber initialized` and `Received frame #X`

---

## Why This Is Needed

Your VirtualBox VM doesn't have real camera hardware (`/dev/video0` doesn't exist). The fixes include:

1. **Publisher**: Now accepts video files via `--file` argument
2. **Subscriber**: Properly configured for headless mode (no GUI)
3. **Dockerfiles**: Fixed XDG_RUNTIME_DIR and Qt platform issues
4. **Compose files**: New `docker-compose.test.yml` for testing

---

## Files Modified

| File | Change |
|------|--------|
| `publisher/camera_publisher.cpp` | Added video file support |
| `Dockerfile.subscriber` | Fixed headless mode |
| `docker-compose.yml` | Added documentation |
| **NEW**: `docker-compose.test.yml` | Test config with synthetic video |
| **NEW**: `generate_test_video.sh` | Generate test video |
| **NEW**: `TESTING_GUIDE.md` | Comprehensive testing guide |

---

## Troubleshooting

### ffmpeg not found when generating video
```bash
# Option 1: Install ffmpeg
sudo apt-get install ffmpeg

# Option 2: Use Python instead (if available)
python3 << 'EOF'
import cv2
import numpy as np

# Create video with test pattern
fourcc = cv2.VideoWriter_fourcc(*'mp4v')
out = cv2.VideoWriter('test_video.mp4', fourcc, 30.0, (640, 480))
for i in range(1800):  # 60 seconds at 30fps
    frame = np.random.randint(0, 256, (480, 640, 3), dtype=np.uint8)
    out.write(frame)
out.release()
EOF
```

### Containers exit immediately
```bash
# View logs
docker compose -f docker-compose.test.yml logs

# Rebuild everything
docker compose -f docker-compose.test.yml down
docker compose -f docker-compose.test.yml build --no-cache
docker compose -f docker-compose.test.yml up
```

### "Received frame" output not showing
```bash
# Check both services are running
docker compose -f docker-compose.test.yml ps

# Check subscriber logs
docker compose -f docker-compose.test.yml logs camera_subscriber_cpp
```

---

## Next Steps

1. **For real camera**: Use regular `docker-compose.yml` on a machine with camera
2. **For production**: See `TESTING_GUIDE.md` for different scenarios
3. **For X11 display**: Add `DISPLAY` and mount X11 socket in compose file
