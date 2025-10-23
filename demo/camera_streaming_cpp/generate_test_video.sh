#!/bin/bash

# Generate a test video file for camera_publisher testing
# This creates a video with a moving test pattern

OUTPUT_FILE="${1:-.test_video.mp4}"
WIDTH="${2:-640}"
HEIGHT="${3:-480}"
FPS="${4:-30}"
DURATION="${5:-60}"

echo "Generating test video..."
echo "Output: $OUTPUT_FILE"
echo "Resolution: ${WIDTH}x${HEIGHT}"
echo "FPS: $FPS"
echo "Duration: ${DURATION}s"

# Use ffmpeg to generate a test video with color bars and moving bar
ffmpeg -f lavfi -i testsrc=s=${WIDTH}x${HEIGHT}:d=${DURATION} -pix_fmt yuv420p -y "$OUTPUT_FILE" 2>&1 | tail -3

if [ -f "$OUTPUT_FILE" ]; then
    echo "Test video created successfully at $OUTPUT_FILE"
    ls -lh "$OUTPUT_FILE"
else
    echo "Failed to create test video"
    exit 1
fi
