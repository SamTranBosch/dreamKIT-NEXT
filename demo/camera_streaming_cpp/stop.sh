#!/bin/bash

# Script to stop Docker containers for camera streaming system
# Supports multiple configurations: default, test, headless

set -e

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

# Default mode
MODE="default"

show_usage() {
    cat << EOF
Usage: ./stop.sh [MODE] [OPTIONS]

Modes:
    default     Stop containers from default mode
    test        Stop containers from test mode
    headless    Stop containers from headless mode
    qml         Stop containers from QML mode
    all         Stop ALL running containers (any mode)

Options:
    -h, --help  Show this help message

Examples:
    ./stop.sh                # Stop default mode containers
    ./stop.sh test          # Stop test mode containers
    ./stop.sh all           # Stop all containers
    ./stop.sh headless      # Stop headless mode containers

EOF
}

# Parse arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        default|test|headless|qml|all)
            MODE="$1"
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

# Check if docker-compose is available
if ! command -v docker-compose &> /dev/null && ! docker compose version &> /dev/null; then
    echo "Error: Docker Compose is not installed"
    exit 1
fi

echo -e "${BLUE}================================${NC}"
echo -e "${BLUE}Stopping Docker Containers${NC}"
echo -e "${BLUE}================================${NC}"
echo ""

# Determine compose file(s) based on mode
case "$MODE" in
    default)
        COMPOSE_FILES=("docker-compose.yml")
        DESCRIPTION="Default mode"
        ;;
    test)
        COMPOSE_FILES=("docker-compose.test.yml")
        DESCRIPTION="Test mode"
        ;;
    headless)
        COMPOSE_FILES=("docker-compose.headless.yml")
        DESCRIPTION="Headless mode"
        ;;
    qml)
        COMPOSE_FILES=("docker-compose.yml")
        DESCRIPTION="QML mode"
        COMPOSE_PROFILE="--profile qml"
        ;;
    all)
        COMPOSE_FILES=("docker-compose.yml" "docker-compose.test.yml" "docker-compose.headless.yml")
        DESCRIPTION="all modes"
        ;;
    *)
        echo "Error: Unknown mode '$MODE'"
        echo ""
        show_usage
        exit 1
        ;;
esac

echo "Stopping services from $DESCRIPTION..."
echo ""

# Stop each compose file
for COMPOSE_FILE in "${COMPOSE_FILES[@]}"; do
    if [ ! -f "$COMPOSE_FILE" ]; then
        continue
    fi

    # Check if any containers from this config are running
    if docker compose -f "$COMPOSE_FILE" ps 2>/dev/null | grep -q "Up"; then
        echo "Stopping containers from $COMPOSE_FILE..."
        if [ -z "$COMPOSE_PROFILE" ]; then
            docker compose -f "$COMPOSE_FILE" down
        else
            docker compose -f "$COMPOSE_FILE" $COMPOSE_PROFILE down
        fi
        echo ""
    fi
done

echo -e "${GREEN}✓ All containers stopped successfully!${NC}"
echo ""
echo "Start services again with:"
echo "  ./start.sh $MODE"
echo ""
