#!/usr/bin/env python3
"""
Camera frame subscriber using DDS and Protobuf.
Receives frames via DDS, deserializes Protobuf, and displays them.
"""

import cv2
import numpy as np
import time
import sys
from cyclonedds.domain import DomainParticipant
from cyclonedds.topic import Topic
from cyclonedds.sub import DataReader
from cyclonedds.util import duration

# Import generated protobuf
sys.path.insert(0, '.')
from proto import camera_frame_pb2


class CameraSubscriber:
    """Subscribes to camera frames using DDS with Protobuf deserialization."""

    def __init__(self, display=True, save_frames=False, output_dir="./frames"):
        """
        Initialize camera subscriber.

        Args:
            display: Show received frames in window
            save_frames: Save frames to disk
            output_dir: Directory to save frames
        """
        self.display = display
        self.save_frames = save_frames
        self.output_dir = output_dir
        self.frame_count = 0
        self.last_frame_time = None

        if self.save_frames:
            import os
            os.makedirs(output_dir, exist_ok=True)
            print(f"Saving frames to: {output_dir}")

        # Initialize DDS
        self._init_dds()

    def _init_dds(self):
        """Initialize DDS participant, topic, and reader."""
        print("Initializing DDS subscriber...")

        # Create DDS domain participant (domain 0)
        self.participant = DomainParticipant(0)

        # Define IDL type for raw bytes (receiving serialized protobuf)
        from cyclonedds.idl import IdlStruct
        from cyclonedds.idl.types import sequence, uint8

        @IdlStruct
        class CameraFrameData:
            data: sequence[uint8]

        # Create topic
        self.topic = Topic(self.participant, "CameraFrames", CameraFrameData)

        # Create data reader
        self.reader = DataReader(self.participant, self.topic)

        print(f"DDS subscriber ready on topic 'CameraFrames'")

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
            return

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
        print("Topic: CameraFrames")
        print("Press Ctrl+C to stop\n")

        start_time = time.time()
        last_stats_time = start_time
        frames_since_stats = 0
        last_frame_id = -1

        try:
            while True:
                # Read available samples
                samples = self.reader.take(10)  # Read up to 10 samples

                for sample in samples:
                    if sample is None:
                        continue

                    try:
                        # Deserialize protobuf
                        proto_msg = camera_frame_pb2.CameraFrame()
                        proto_msg.ParseFromString(bytes(sample.data))

                        # Check for dropped frames
                        if last_frame_id >= 0:
                            dropped = proto_msg.metadata.frame_id - last_frame_id - 1
                            if dropped > 0:
                                print(f"WARNING: Dropped {dropped} frames")

                        last_frame_id = proto_msg.metadata.frame_id

                        # Process frame
                        if not self.process_frame(proto_msg):
                            return

                        frames_since_stats += 1

                    except Exception as e:
                        print(f"Error processing frame: {e}")

                # Print stats every second
                current_time = time.time()
                if current_time - last_stats_time >= 1.0:
                    if frames_since_stats > 0:
                        actual_fps = frames_since_stats / (current_time - last_stats_time)
                        print(f"Received {self.frame_count} frames | FPS: {actual_fps:.1f}")
                    last_stats_time = current_time
                    frames_since_stats = 0

                # Check duration
                if duration_sec and (current_time - start_time) >= duration_sec:
                    break

                # Small sleep to prevent busy-waiting
                time.sleep(0.001)

        except KeyboardInterrupt:
            print("\nStopping subscriber...")
        finally:
            self.cleanup()

    def cleanup(self):
        """Release resources."""
        print(f"\nTotal frames received: {self.frame_count}")
        if self.display:
            cv2.destroyAllWindows()
        print("Camera subscriber stopped")


if __name__ == "__main__":
    import argparse

    parser = argparse.ArgumentParser(description="Camera DDS Subscriber with Protobuf")
    parser.add_argument("--no-display", action="store_true", help="Don't display frames")
    parser.add_argument("--save-frames", action="store_true", help="Save frames to disk")
    parser.add_argument("--output-dir", type=str, default="./frames",
                       help="Output directory for saved frames")
    parser.add_argument("--duration", type=int, help="Duration in seconds (default: infinite)")

    args = parser.parse_args()

    try:
        subscriber = CameraSubscriber(
            display=not args.no_display,
            save_frames=args.save_frames,
            output_dir=args.output_dir
        )
        subscriber.run(duration_sec=args.duration)
    except Exception as e:
        print(f"Error: {e}")
        sys.exit(1)
