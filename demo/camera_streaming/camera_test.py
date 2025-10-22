#!/usr/bin/env python3
"""
Simple camera streaming test script.
Press 'q' to quit the video stream.
"""

import cv2
import sys

def test_camera_stream(camera_index=0):
    """Test camera streaming by displaying video feed."""
    print(f"Attempting to open camera device {camera_index}...")

    # Open the camera
    cap = cv2.VideoCapture(camera_index)

    if not cap.isOpened():
        print(f"Error: Could not open camera device {camera_index}")
        print("Try checking available devices with: ls /dev/video*")
        return False

    # Get camera properties
    width = int(cap.get(cv2.CAP_PROP_FRAME_WIDTH))
    height = int(cap.get(cv2.CAP_PROP_FRAME_HEIGHT))
    fps = int(cap.get(cv2.CAP_PROP_FPS))

    print(f"Camera opened successfully!")
    print(f"Resolution: {width}x{height}")
    print(f"FPS: {fps}")
    print("\nStreaming video... Press 'q' to quit")

    frame_count = 0

    try:
        while True:
            # Capture frame-by-frame
            ret, frame = cap.read()

            if not ret:
                print("Error: Failed to capture frame")
                break

            frame_count += 1

            # Add frame counter overlay
            cv2.putText(frame, f"Frame: {frame_count}", (10, 30),
                       cv2.FONT_HERSHEY_SIMPLEX, 1, (0, 255, 0), 2)

            # Display the frame
            cv2.imshow('Camera Test - Press Q to quit', frame)

            # Check for 'q' key to quit
            if cv2.waitKey(1) & 0xFF == ord('q'):
                print(f"\nStopping stream. Total frames captured: {frame_count}")
                break

    except KeyboardInterrupt:
        print(f"\nInterrupted. Total frames captured: {frame_count}")

    finally:
        # Release resources
        cap.release()
        cv2.destroyAllWindows()
        print("Camera released and windows closed.")

    return True

if __name__ == "__main__":
    # Default to /dev/video0 (camera_index=0)
    camera_index = 0

    # Allow specifying camera device via command line
    if len(sys.argv) > 1:
        try:
            camera_index = int(sys.argv[1])
        except ValueError:
            print(f"Invalid camera index: {sys.argv[1]}")
            print("Usage: python camera_test.py [camera_index]")
            sys.exit(1)

    success = test_camera_stream(camera_index)
    sys.exit(0 if success else 1)
