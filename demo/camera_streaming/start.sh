#!/bin/bash
# Start camera streaming containers

set -e

echo "======================================"
echo "Starting Camera Streaming Containers"
echo "======================================"

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check if images exist
if ! docker images | grep -q "camera-publisher"; then
    echo -e "${YELLOW}Warning: Publisher image not found. Building...${NC}"
    ./build.sh
fi

# Parse command line arguments
DETACHED="-d"
CAMERA_INDEX=0
CAMERA_ID="camera_0"

while [[ $# -gt 0 ]]; do
    case $1 in
        --foreground|-f)
            DETACHED=""
            shift
            ;;
        --camera)
            CAMERA_INDEX="$2"
            shift 2
            ;;
        --camera-id)
            CAMERA_ID="$2"
            shift 2
            ;;
        --help|-h)
            echo "Usage: $0 [OPTIONS]"
            echo ""
            echo "Options:"
            echo "  -f, --foreground    Run in foreground (default: background)"
            echo "  --camera INDEX      Camera device index (default: 0)"
            echo "  --camera-id ID      Camera identifier (default: camera_0)"
            echo "  -h, --help          Show this help message"
            exit 0
            ;;
        *)
            echo "Unknown option: $1"
            echo "Use --help for usage information"
            exit 1
            ;;
    esac
done

# Set environment variables
export CAMERA_INDEX
export CAMERA_ID

# Setup X11 for GUI display
echo -e "${BLUE}Setting up X11 for GUI display...${NC}"
chmod +x setup_x11.sh
./setup_x11.sh

# Start containers
echo -e "${BLUE}Starting containers...${NC}"
if [ -z "$DETACHED" ]; then
    echo -e "${YELLOW}Running in foreground mode (Ctrl+C to stop)${NC}"
    docker-compose up
else
    docker-compose up $DETACHED
    echo ""
    echo -e "${GREEN}✓ Containers started successfully${NC}"
    echo ""
    echo "======================================"
    echo "Container Status:"
    echo "======================================"
    docker-compose ps
    echo ""
    echo "======================================"
    echo "View Logs:"
    echo "======================================"
    echo "  Publisher:  docker-compose logs -f publisher"
    echo "  Subscriber: docker-compose logs -f subscriber"
    echo "  Both:       docker-compose logs -f"
    echo ""
    echo "======================================"
    echo "Stop Containers:"
    echo "======================================"
    echo "  ./stop.sh"
    echo ""
fi
