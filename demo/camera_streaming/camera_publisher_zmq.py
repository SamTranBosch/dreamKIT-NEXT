#!/usr/bin/env python3
"""
Camera frame publisher using ZeroMQ and Protobuf.
Captures frames from camera, serializes with Protobuf, and publishes via ZeroMQ.
Alternative to DDS - easier to install and setup.
"""

import cv2
import time
import sys
import zmq

# Import generated protobuf
sys.path.insert(0, '.')
from proto import camera_frame_pb2


class CameraPublisherZMQ:
    """Publishes camera frames using ZeroMQ with Protobuf serialization."""

    def __init__(self, camera_index=0, camera_id="camera_0",
                 encoding="JPEG", quality=85, port=5555):
        """
        Initialize camera publisher.

        Args:
            camera_index: Camera device index (default 0 for /dev/video0)
            camera_id: Unique identifier for this camera
            encoding: Image encoding (JPEG, PNG, BGR8)
            quality: JPEG quality (1-100)
            port: ZeroMQ port to publish on
        """
        self.camera_index = camera_index
        self.camera_id = camera_id
        self.encoding = encoding
        self.quality = quality
        self.port = port
        self.frame_count = 0

        # Initialize camera
        print(f"Opening camera device {camera_index}...")
        self.cap = cv2.VideoCapture(camera_index)
        if not self.cap.isOpened():
            raise RuntimeError(f"Failed to open camera {camera_index}")

        # Get camera properties
        self.width = int(self.cap.get(cv2.CAP_PROP_FRAME_WIDTH))
        self.height = int(self.cap.get(cv2.CAP_PROP_FRAME_HEIGHT))
        self.fps = int(self.cap.get(cv2.CAP_PROP_FPS))

        print(f"Camera opened: {self.width}x{self.height} @ {self.fps} FPS")

        # Initialize ZeroMQ
        self._init_zmq()

    def _init_zmq(self):
        """Initialize ZeroMQ publisher socket."""
        print("Initializing ZeroMQ publisher...")

        # Create ZeroMQ context and PUB socket
        self.context = zmq.Context()
        self.socket = self.context.socket(zmq.PUB)

        # Bind to port
        bind_addr = f"tcp://*:{self.port}"
        self.socket.bind(bind_addr)

        # Set high water mark to prevent buffering too many messages
        self.socket.setsockopt(zmq.SNDHWM, 10)

        print(f"ZeroMQ publisher ready on {bind_addr}")
        print("Waiting 1 second for subscribers to connect...")
        time.sleep(1)  # Give subscribers time to connect

    def _encode_frame(self, frame):
        """Encode frame based on specified encoding."""
        if self.encoding == "JPEG":
            encode_param = [int(cv2.IMWRITE_JPEG_QUALITY), self.quality]
            result, encoded = cv2.imencode('.jpg', frame, encode_param)
            encoding_type = camera_frame_pb2.JPEG
        elif self.encoding == "PNG":
            result, encoded = cv2.imencode('.png', frame)
            encoding_type = camera_frame_pb2.PNG
        elif self.encoding == "BGR8":
            encoded = frame.tobytes()
            result = True
            encoding_type = camera_frame_pb2.BGR8
        else:
            raise ValueError(f"Unsupported encoding: {self.encoding}")

        if not result:
            raise RuntimeError("Failed to encode frame")

        return encoded, encoding_type

    def _create_protobuf_message(self, encoded_data, encoding_type):
        """Create protobuf message for frame."""
        # Create timestamp
        current_time = time.time()
        timestamp = camera_frame_pb2.Timestamp()
        timestamp.seconds = int(current_time)
        timestamp.nanoseconds = int((current_time % 1) * 1e9)

        # Create metadata
        metadata = camera_frame_pb2.FrameMetadata()
        metadata.frame_id = self.frame_count
        metadata.timestamp.CopyFrom(timestamp)
        metadata.camera_id = self.camera_id
        metadata.width = self.width
        metadata.height = self.height
        metadata.encoding = encoding_type

        # Create frame message
        frame_msg = camera_frame_pb2.CameraFrame()
        frame_msg.metadata.CopyFrom(metadata)
        frame_msg.image_data = bytes(encoded_data)
        frame_msg.data_size = len(encoded_data)

        return frame_msg

    def publish_frame(self):
        """Capture and publish a single frame."""
        # Capture frame
        ret, frame = self.cap.read()
        if not ret:
            print("Failed to capture frame")
            return False

        # Encode frame
        encoded_data, encoding_type = self._encode_frame(frame)

        # Create protobuf message
        proto_msg = self._create_protobuf_message(encoded_data, encoding_type)

        # Serialize protobuf to bytes
        serialized_data = proto_msg.SerializeToString()

        # Publish via ZeroMQ (topic: camera_id, data: serialized protobuf)
        self.socket.send_multipart([
            self.camera_id.encode('utf-8'),  # Topic
            serialized_data                   # Data
        ])

        self.frame_count += 1

        return True

    def run(self, duration_sec=None, show_preview=False):
        """
        Run continuous publishing.

        Args:
            duration_sec: Duration to run (None for infinite)
            show_preview: Show local preview window
        """
        print(f"\nPublishing frames from camera '{self.camera_id}'...")
        print(f"Port: {self.port}")
        print(f"Encoding: {self.encoding}")
        print("Press Ctrl+C to stop\n")

        start_time = time.time()
        last_stats_time = start_time
        frames_since_stats = 0

        try:
            while True:
                loop_start = time.time()

                # Capture and publish frame
                ret, frame = self.cap.read()
                if not ret:
                    print("Failed to capture frame")
                    break

                # Encode frame
                encoded_data, encoding_type = self._encode_frame(frame)

                # Create and publish protobuf message
                proto_msg = self._create_protobuf_message(encoded_data, encoding_type)
                serialized_data = proto_msg.SerializeToString()
                self.socket.send_multipart([
                    self.camera_id.encode('utf-8'),
                    serialized_data
                ])

                self.frame_count += 1
                frames_since_stats += 1

                # Show preview if requested
                if show_preview:
                    cv2.putText(frame, f"Frame: {self.frame_count}", (10, 30),
                               cv2.FONT_HERSHEY_SIMPLEX, 1, (0, 255, 0), 2)
                    cv2.imshow('Publisher Preview - Press Q to quit', frame)
                    if cv2.waitKey(1) & 0xFF == ord('q'):
                        break

                # Print stats every second
                current_time = time.time()
                if current_time - last_stats_time >= 1.0:
                    actual_fps = frames_since_stats / (current_time - last_stats_time)
                    data_kb = proto_msg.data_size / 1024.0
                    print(f"Published {self.frame_count} frames | FPS: {actual_fps:.1f} | Size: {data_kb:.1f} KB")
                    last_stats_time = current_time
                    frames_since_stats = 0

                # Check duration
                if duration_sec and (current_time - start_time) >= duration_sec:
                    break

                # Rate limiting to match camera FPS
                elapsed = time.time() - loop_start
                sleep_time = max(0, (1.0 / self.fps) - elapsed)
                if sleep_time > 0:
                    time.sleep(sleep_time)

        except KeyboardInterrupt:
            print("\nStopping publisher...")
        finally:
            self.cleanup()

    def cleanup(self):
        """Release resources."""
        print(f"\nTotal frames published: {self.frame_count}")
        self.cap.release()
        cv2.destroyAllWindows()
        self.socket.close()
        self.context.term()
        print("Camera publisher stopped")


if __name__ == "__main__":
    import argparse

    parser = argparse.ArgumentParser(description="Camera ZeroMQ Publisher with Protobuf")
    parser.add_argument("--camera", type=int, default=0, help="Camera device index (default: 0)")
    parser.add_argument("--camera-id", type=str, default="camera_0", help="Camera identifier")
    parser.add_argument("--encoding", choices=["JPEG", "PNG", "BGR8"], default="JPEG",
                       help="Image encoding (default: JPEG)")
    parser.add_argument("--quality", type=int, default=85, help="JPEG quality 1-100 (default: 85)")
    parser.add_argument("--port", type=int, default=5555, help="ZeroMQ port (default: 5555)")
    parser.add_argument("--duration", type=int, help="Duration in seconds (default: infinite)")
    parser.add_argument("--preview", action="store_true", help="Show preview window")

    args = parser.parse_args()

    try:
        publisher = CameraPublisherZMQ(
            camera_index=args.camera,
            camera_id=args.camera_id,
            encoding=args.encoding,
            quality=args.quality,
            port=args.port
        )
        publisher.run(duration_sec=args.duration, show_preview=args.preview)
    except Exception as e:
        print(f"Error: {e}")
        import traceback
        traceback.print_exc()
        sys.exit(1)
