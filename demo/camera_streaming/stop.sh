#!/bin/bash
# Stop camera streaming containers

set -e

echo "======================================"
echo "Stopping Camera Streaming Containers"
echo "======================================"

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Parse command line arguments
REMOVE_VOLUMES=false
REMOVE_IMAGES=false

while [[ $# -gt 0 ]]; do
    case $1 in
        --remove-volumes|-v)
            REMOVE_VOLUMES=true
            shift
            ;;
        --remove-images|-i)
            REMOVE_IMAGES=true
            shift
            ;;
        --clean|-c)
            REMOVE_VOLUMES=true
            REMOVE_IMAGES=true
            shift
            ;;
        --help|-h)
            echo "Usage: $0 [OPTIONS]"
            echo ""
            echo "Options:"
            echo "  -v, --remove-volumes  Remove volumes"
            echo "  -i, --remove-images   Remove images"
            echo "  -c, --clean           Remove volumes and images"
            echo "  -h, --help            Show this help message"
            exit 0
            ;;
        *)
            echo "Unknown option: $1"
            echo "Use --help for usage information"
            exit 1
            ;;
    esac
done

# Stop containers
echo -e "${BLUE}Stopping containers...${NC}"
docker-compose stop
echo -e "${GREEN}✓ Containers stopped${NC}"
echo ""

# Remove containers
echo -e "${BLUE}Removing containers...${NC}"
docker-compose rm -f
echo -e "${GREEN}✓ Containers removed${NC}"
echo ""

# Remove volumes if requested
if [ "$REMOVE_VOLUMES" = true ]; then
    echo -e "${BLUE}Removing volumes...${NC}"
    docker-compose down -v
    echo -e "${GREEN}✓ Volumes removed${NC}"
    echo ""
fi

# Remove images if requested
if [ "$REMOVE_IMAGES" = true ]; then
    echo -e "${BLUE}Removing images...${NC}"
    docker rmi camera-publisher:latest camera-subscriber:latest 2>/dev/null || true
    echo -e "${GREEN}✓ Images removed${NC}"
    echo ""
fi

# Show current status
echo "======================================"
echo "Current Status:"
echo "======================================"
echo -e "${BLUE}Running containers:${NC}"
docker ps --filter "name=camera-" || echo "  (none)"
echo ""

if [ "$REMOVE_IMAGES" = false ]; then
    echo -e "${BLUE}Available images:${NC}"
    docker images | grep -E "camera-(publisher|subscriber)" || echo "  (none)"
    echo ""
fi

echo -e "${GREEN}Cleanup complete!${NC}"
