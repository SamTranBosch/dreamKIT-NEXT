#!/bin/bash
# Quick test script - runs publisher and subscriber in background

echo "Starting camera publisher..."
python3 camera_publisher_dds.py --duration 10 &
PUB_PID=$!

sleep 2

echo "Starting camera subscriber..."
python3 camera_subscriber_dds.py --duration 10 &
SUB_PID=$!

echo ""
echo "Running test for 10 seconds..."
echo "Publisher PID: $PUB_PID"
echo "Subscriber PID: $SUB_PID"

wait $PUB_PID
wait $SUB_PID

echo ""
echo "Test complete!"
