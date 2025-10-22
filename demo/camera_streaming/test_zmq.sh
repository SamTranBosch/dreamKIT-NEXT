#!/bin/bash
# Test ZMQ publisher and subscriber

echo "Starting subscriber first..."
python3 camera_subscriber_zmq.py --duration 10 --no-display &
SUB_PID=$!

echo "Waiting 2 seconds for subscriber to be ready..."
sleep 2

echo "Starting publisher..."
python3 camera_publisher_zmq.py --duration 8 &
PUB_PID=$!

echo ""
echo "Test running..."
echo "Subscriber PID: $SUB_PID"
echo "Publisher PID: $PUB_PID"
echo ""

wait $PUB_PID
wait $SUB_PID

echo ""
echo "Test complete!"
