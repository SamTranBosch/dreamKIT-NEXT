#!/bin/bash
# Monitor the dreamKIT camera system in real-time
# Shows backend and frontend logs side-by-side

echo "╔════════════════════════════════════════════════════════╗"
echo "║   dreamKIT Camera System Monitor                      ║"
echo "╚════════════════════════════════════════════════════════╝"
echo ""
echo "Monitoring containers:"
echo "  - Backend:  dreamkit-backend-v4l2"
echo "  - Frontend: dreamkit-frontend-new"
echo ""
echo "Press Ctrl+C to stop"
echo ""
echo "─────────────────────────────────────────────────────────"

# Function to print colored output
print_backend() {
    echo -e "\033[32m[BACKEND]\033[0m  $1"
}

print_frontend() {
    echo -e "\033[34m[FRONTEND]\033[0m $1"
}

# Follow logs from both containers
docker logs -f dreamkit-backend-v4l2 2>&1 | while read line; do
    # Filter for camera-related logs
    if echo "$line" | grep -iE "camera|frame|stream|grpc.*Camera" > /dev/null; then
        print_backend "$line"
    fi
done &
BACKEND_PID=$!

docker logs -f dreamkit-frontend-new 2>&1 | while read line; do
    # Filter for camera-related logs, exclude Qt debug spam
    if echo "$line" | grep -vE "^qt\." | grep -iE "camera|frame|stream|qml:|Starting|Configuring|Found" > /dev/null; then
        print_frontend "$line"
    fi
done &
FRONTEND_PID=$!

# Wait for Ctrl+C
trap "kill $BACKEND_PID $FRONTEND_PID 2>/dev/null; exit" INT TERM

wait
