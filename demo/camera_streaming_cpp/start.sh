#!/bin/bash

# Script to start Docker containers for camera streaming system
# Supports multiple configurations: default, test, headless

set -e

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Default mode
MODE="default"

show_usage() {
    cat << EOF
Usage: ./start.sh [MODE] [OPTIONS]

Modes:
    default     Start with real camera and X11 GUI (default)
    test        Start with test video file (good for VirtualBox/CI/CD)
    headless    Start without X11 display (server mode)
    qml         Start with QML-based GUI (requires default mode with QML profile)

Options:
    -h, --help  Show this help message
    -f, --follow Follow logs after starting

Examples:
    ./start.sh                    # Start in default mode
    ./start.sh test              # Start in test mode with video file
    ./start.sh headless          # Start in headless mode
    ./start.sh test -f           # Start test mode and follow logs
    ./start.sh default --follow  # Start default mode and follow logs

EOF
}

# Parse arguments
FOLLOW_LOGS=false

while [[ $# -gt 0 ]]; do
    case $1 in
        default|test|headless|qml)
            MODE="$1"
            shift
            ;;
        -f|--follow)
            FOLLOW_LOGS=true
            shift
            ;;
        -h|--help)
            show_usage
            exit 0
            ;;
        *)
            echo "Unknown option: $1"
            echo ""
            show_usage
            exit 1
            ;;
    esac
done

# Check if docker and docker-compose are available
if ! command -v docker &> /dev/null; then
    echo "Error: Docker is not installed"
    exit 1
fi

if ! command -v docker-compose &> /dev/null && ! docker compose version &> /dev/null; then
    echo "Error: Docker Compose is not installed"
    exit 1
fi

# Determine compose file based on mode
case "$MODE" in
    default)
        COMPOSE_FILE="docker-compose.yml"
        DESCRIPTION="Default (Real Camera + X11 GUI)"
        ;;
    test)
        COMPOSE_FILE="docker-compose.test.yml"
        DESCRIPTION="Test (Video File + X11 GUI)"
        ;;
    headless)
        COMPOSE_FILE="docker-compose.headless.yml"
        DESCRIPTION="Headless (No X11 Display)"
        ;;
    qml)
        COMPOSE_FILE="docker-compose.yml"
        COMPOSE_PROFILE="--profile qml"
        DESCRIPTION="QML GUI (Real Camera + QML)"
        ;;
    *)
        echo "Error: Unknown mode '$MODE'"
        echo ""
        show_usage
        exit 1
        ;;
esac

echo -e "${BLUE}================================${NC}"
echo -e "${BLUE}Starting Docker Containers${NC}"
echo -e "${BLUE}Mode: ${YELLOW}$DESCRIPTION${NC}"
echo -e "${BLUE}================================${NC}"
echo ""

# Check if compose file exists
if [ ! -f "$COMPOSE_FILE" ]; then
    echo -e "${RED}Error: $COMPOSE_FILE not found${NC}"
    exit 1
fi

# Start the services in detached mode
echo "Starting services..."
if [ -z "$COMPOSE_PROFILE" ]; then
    docker compose -f "$COMPOSE_FILE" up -d
else
    docker compose -f "$COMPOSE_FILE" $COMPOSE_PROFILE up -d
fi

echo ""
echo -e "${GREEN}✓ Services started successfully!${NC}"
echo ""
echo "Services running:"
if [ -z "$COMPOSE_PROFILE" ]; then
    docker compose -f "$COMPOSE_FILE" ps
else
    docker compose -f "$COMPOSE_FILE" $COMPOSE_PROFILE ps
fi

echo ""
echo "View logs with:"
echo "  docker compose -f $COMPOSE_FILE logs -f"
echo ""
echo "Stop services with:"
echo "  ./stop.sh $MODE"
echo ""

# Follow logs if requested
if [ "$FOLLOW_LOGS" = true ]; then
    echo -e "${YELLOW}Following logs (press Ctrl+C to exit)...${NC}"
    echo ""
    if [ -z "$COMPOSE_PROFILE" ]; then
        docker compose -f "$COMPOSE_FILE" logs -f
    else
        docker compose -f "$COMPOSE_FILE" $COMPOSE_PROFILE logs -f
    fi
fi
