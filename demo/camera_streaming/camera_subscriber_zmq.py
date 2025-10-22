#!/usr/bin/env python3
"""
Camera frame subscriber using ZeroMQ and Protobuf.
Receives frames via ZeroMQ, deserializes Protobuf, and displays them.
Alternative to DDS - easier to install and setup.
"""

import cv2
import numpy as np
import time
import sys
import zmq

# Import generated protobuf
sys.path.insert(0, '.')
from proto import camera_frame_pb2


class CameraSubscriberZMQ:
    """Subscribes to camera frames using ZeroMQ with Protobuf deserialization."""

    def __init__(self, host="localhost", port=5555, camera_id="camera_0",
                 display=True, save_frames=False, output_dir="./frames"):
        """
        Initialize camera subscriber.

        Args:
            host: Publisher host address
            port: Publisher port
            camera_id: Camera topic to subscribe to
            display: Show received frames in window
            save_frames: Save frames to disk
            output_dir: Directory to save frames
        """
        self.host = host
        self.port = port
        self.camera_id = camera_id
        self.display = display
        self.save_frames = save_frames
        self.output_dir = output_dir
        self.frame_count = 0
        self.last_frame_time = None

        if self.save_frames:
            import os
            os.makedirs(output_dir, exist_ok=True)
            print(f"Saving frames to: {output_dir}")

        # Initialize ZeroMQ
        self._init_zmq()

    def _init_zmq(self):
        """Initialize ZeroMQ subscriber socket."""
        print("Initializing ZeroMQ subscriber...")

        # Create ZeroMQ context and SUB socket
        self.context = zmq.Context()
        self.socket = self.context.socket(zmq.SUB)

        # Connect to publisher
        connect_addr = f"tcp://{self.host}:{self.port}"
        self.socket.connect(connect_addr)

        # Subscribe to camera topic
        self.socket.setsockopt_string(zmq.SUBSCRIBE, self.camera_id)

        # Set receive timeout
        self.socket.setsockopt(zmq.RCVTIMEO, 1000)  # 1 second timeout

        print(f"ZeroMQ subscriber connected to {connect_addr}")
        print(f"Subscribed to topic: {self.camera_id}")

    def _decode_frame(self, image_data, metadata):
        """Decode frame based on encoding type."""
        if metadata.encoding == camera_frame_pb2.JPEG or metadata.encoding == camera_frame_pb2.PNG:
            # Decode compressed image
            nparr = np.frombuffer(image_data, np.uint8)
            frame = cv2.imdecode(nparr, cv2.IMREAD_COLOR)
        elif metadata.encoding == camera_frame_pb2.BGR8:
            # Raw BGR data
            frame = np.frombuffer(image_data, dtype=np.uint8)
            frame = frame.reshape((metadata.height, metadata.width, 3))
        else:
            raise ValueError(f"Unsupported encoding: {metadata.encoding}")

        return frame

    def process_frame(self, proto_msg):
        """Process received protobuf message."""
        metadata = proto_msg.metadata

        # Decode image
        frame = self._decode_frame(proto_msg.image_data, metadata)

        if frame is None:
            print(f"Failed to decode frame {metadata.frame_id}")
            return True

        # Calculate latency
        current_time = time.time()
        frame_timestamp = metadata.timestamp.seconds + metadata.timestamp.nanoseconds / 1e9
        latency_ms = (current_time - frame_timestamp) * 1000

        # Update stats
        self.frame_count += 1
        self.last_frame_time = current_time

        # Add overlay with metadata
        info_text = [
            f"Camera: {metadata.camera_id}",
            f"Frame: {metadata.frame_id}",
            f"Resolution: {metadata.width}x{metadata.height}",
            f"Encoding: {camera_frame_pb2.Encoding.Name(metadata.encoding)}",
            f"Size: {proto_msg.data_size / 1024:.1f} KB",
            f"Latency: {latency_ms:.1f} ms",
        ]

        y_offset = 30
        for i, text in enumerate(info_text):
            cv2.putText(frame, text, (10, y_offset + i * 30),
                       cv2.FONT_HERSHEY_SIMPLEX, 0.6, (0, 255, 0), 2)

        # Display frame
        if self.display:
            cv2.imshow('Camera Subscriber - Press Q to quit', frame)
            if cv2.waitKey(1) & 0xFF == ord('q'):
                return False

        # Save frame
        if self.save_frames:
            filename = f"{self.output_dir}/frame_{metadata.frame_id:06d}.jpg"
            cv2.imwrite(filename, frame)

        return True

    def run(self, duration_sec=None):
        """
        Run continuous subscription.

        Args:
            duration_sec: Duration to run (None for infinite)
        """
        print("\nSubscribing to camera frames...")
        print(f"Topic: {self.camera_id}")
        print("Press Ctrl+C to stop\n")

        start_time = time.time()
        last_stats_time = start_time
        frames_since_stats = 0
        last_frame_id = -1

        try:
            while True:
                try:
                    # Receive message (topic + data)
                    topic, data = self.socket.recv_multipart()

                    # Deserialize protobuf
                    proto_msg = camera_frame_pb2.CameraFrame()
                    proto_msg.ParseFromString(data)

                    # Check for dropped frames
                    if last_frame_id >= 0:
                        dropped = proto_msg.metadata.frame_id - last_frame_id - 1
                        if dropped > 0:
                            print(f"WARNING: Dropped {dropped} frames")

                    last_frame_id = proto_msg.metadata.frame_id

                    # Process frame
                    if not self.process_frame(proto_msg):
                        break

                    frames_since_stats += 1

                except zmq.Again:
                    # Timeout - no message received
                    pass
                except Exception as e:
                    print(f"Error processing frame: {e}")
                    import traceback
                    traceback.print_exc()

                # Print stats every second
                current_time = time.time()
                if current_time - last_stats_time >= 1.0:
                    if frames_since_stats > 0:
                        actual_fps = frames_since_stats / (current_time - last_stats_time)
                        print(f"Received {self.frame_count} frames | FPS: {actual_fps:.1f}")
                    else:
                        print("No frames received in the last second...")
                    last_stats_time = current_time
                    frames_since_stats = 0

                # Check duration
                if duration_sec and (current_time - start_time) >= duration_sec:
                    break

        except KeyboardInterrupt:
            print("\nStopping subscriber...")
        finally:
            self.cleanup()

    def cleanup(self):
        """Release resources."""
        print(f"\nTotal frames received: {self.frame_count}")
        if self.display:
            cv2.destroyAllWindows()
        self.socket.close()
        self.context.term()
        print("Camera subscriber stopped")


if __name__ == "__main__":
    import argparse

    parser = argparse.ArgumentParser(description="Camera ZeroMQ Subscriber with Protobuf")
    parser.add_argument("--host", type=str, default="localhost",
                       help="Publisher host (default: localhost)")
    parser.add_argument("--port", type=int, default=5555,
                       help="Publisher port (default: 5555)")
    parser.add_argument("--camera-id", type=str, default="camera_0",
                       help="Camera topic to subscribe to")
    parser.add_argument("--no-display", action="store_true", help="Don't display frames")
    parser.add_argument("--save-frames", action="store_true", help="Save frames to disk")
    parser.add_argument("--output-dir", type=str, default="./frames",
                       help="Output directory for saved frames")
    parser.add_argument("--duration", type=int, help="Duration in seconds (default: infinite)")

    args = parser.parse_args()

    try:
        subscriber = CameraSubscriberZMQ(
            host=args.host,
            port=args.port,
            camera_id=args.camera_id,
            display=not args.no_display,
            save_frames=args.save_frames,
            output_dir=args.output_dir
        )
        subscriber.run(duration_sec=args.duration)
    except Exception as e:
        print(f"Error: {e}")
        import traceback
        traceback.print_exc()
        sys.exit(1)
