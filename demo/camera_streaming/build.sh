#!/bin/bash
# Build Docker images for camera streaming

set -e

echo "======================================"
echo "Building Camera Streaming Docker Images"
echo "======================================"

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Build publisher image
echo -e "${BLUE}Building Publisher Image...${NC}"
docker build -t camera-publisher:latest -f Dockerfile.publisher .
echo -e "${GREEN}✓ Publisher image built successfully${NC}"
echo ""

# Build subscriber image
echo -e "${BLUE}Building Subscriber Image...${NC}"
docker build -t camera-subscriber:latest -f Dockerfile.subscriber .
echo -e "${GREEN}✓ Subscriber image built successfully${NC}"
echo ""

# # Or use docker-compose to build both
# echo -e "${BLUE}Building with docker-compose...${NC}"
# docker-compose build
# echo -e "${GREEN}✓ All images built successfully${NC}"
# echo ""

# Show built images
echo "======================================"
echo "Built Images:"
echo "======================================"
docker images | grep -E "camera-(publisher|subscriber)|REPOSITORY"
echo ""

echo -e "${GREEN}Build complete! Use ./start.sh to run the containers.${NC}"
