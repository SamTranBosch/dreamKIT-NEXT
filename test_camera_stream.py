#!/usr/bin/env python3
"""
Simple script to test camera streaming via gRPC
Tests the backend camera service directly
"""

import sys
import grpc
import time

# Add the proto generated files to path
sys.path.insert(0, '/home/sdv-orin/working/dreamKIT-NEXT/frontend/generated')

try:
    import services_pb2
    import services_pb2_grpc
except ImportError:
    print("ERROR: Proto files not found. Please generate them first.")
    print("Run: cd proto && ./build-proto-gen.sh")
    sys.exit(1)

def test_camera_stream(backend_address="localhost:50053"):
    """Test camera streaming from backend"""

    print("=" * 60)
    print("  dreamKIT Camera Stream Test")
    print(f"  Backend: {backend_address}")
    print("=" * 60)
    print()

    # Create gRPC channel
    print(f"[1] Connecting to {backend_address}...")
    channel = grpc.insecure_channel(backend_address)
    stub = services_pb2_grpc.CameraServiceStub(channel)

    try:
        # Test 1: Get available cameras
        print("[2] Getting available cameras...")
        request = services_pb2.Empty()
        response = stub.GetCameras(request, timeout=5.0)

        print(f"✓ Found {len(response.cameras)} cameras:")
        for cam in response.cameras:
            print(f"  - {cam.id}: {cam.name} ({cam.device_path})")

        if len(response.cameras) == 0:
            print("ERROR: No cameras found!")
            return

        # Use the first camera
        camera_id = response.cameras[0].id
        print(f"\n[3] Testing camera: {camera_id}")

        # Test 2: Configure camera
        print(f"[4] Configuring camera {camera_id}...")
        config_request = services_pb2.CameraConfig()
        config_request.camera_id = camera_id
        config_request.width = 640
        config_request.height = 480
        config_request.fps = 30
        config_request.format = "MJPEG"

        config_response = stub.ConfigureCamera(config_request, timeout=5.0)

        if config_response.success:
            print(f"✓ Camera configured: {config_response.message}")
        else:
            print(f"✗ Configuration failed: {config_response.message}")
            return

        # Test 3: Start streaming
        print(f"\n[5] Starting camera stream...")
        stream_request = services_pb2.CameraStreamRequest()
        stream_request.camera_id = camera_id
        stream_request.quality = "medium"

        frame_count = 0
        start_time = time.time()

        print("Receiving frames (Press Ctrl+C to stop)...")
        print("-" * 60)

        try:
            for frame in stub.StreamReverseCamera(stream_request, timeout=30.0):
                frame_count += 1

                # Print frame info
                if frame_count % 10 == 0:  # Print every 10 frames
                    elapsed = time.time() - start_time
                    fps = frame_count / elapsed if elapsed > 0 else 0
                    print(f"Frame {frame_count:4d}: {frame.width}x{frame.height} "
                          f"{frame.format:8s} {len(frame.data):8d} bytes | "
                          f"FPS: {fps:5.1f}")

                # Stop after 100 frames for testing
                if frame_count >= 100:
                    print("\n✓ Received 100 frames, stopping test...")
                    break

        except KeyboardInterrupt:
            print("\n\nInterrupted by user")
        except grpc.RpcError as e:
            print(f"\n✗ Stream error: {e.code()} - {e.details()}")

        # Print summary
        elapsed = time.time() - start_time
        avg_fps = frame_count / elapsed if elapsed > 0 else 0

        print("-" * 60)
        print(f"\n[6] Summary:")
        print(f"  Total frames: {frame_count}")
        print(f"  Duration: {elapsed:.2f} seconds")
        print(f"  Average FPS: {avg_fps:.2f}")

        if frame_count > 0:
            print("\n✓ SUCCESS: Camera streaming is working!")
        else:
            print("\n✗ FAIL: No frames received")

    except grpc.RpcError as e:
        print(f"\n✗ gRPC Error: {e.code()} - {e.details()}")
    except Exception as e:
        print(f"\n✗ Error: {e}")
    finally:
        channel.close()
        print("\nConnection closed.")

if __name__ == "__main__":
    backend = sys.argv[1] if len(sys.argv) > 1 else "localhost:50053"
    test_camera_stream(backend)
