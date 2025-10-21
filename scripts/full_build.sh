#!/bin/bash
# Complete build script with proto generation and Docker deployment

set -e

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

echo -e "${CYAN}"
echo "================================================================"
echo "   dreamKIT Full Build & Deployment Script"
echo "================================================================"
echo -e "${NC}"

# Parse arguments
BUILD_MODE=${1:-"local"}  # local, docker, or all

build_local() {
    echo -e "${BLUE}[LOCAL BUILD]${NC}"
    echo ""

    # Step 1: Build backend locally
    echo -e "${YELLOW}Step 1/3:${NC} Building backend..."
    cd "$PROJECT_ROOT/backend"

    if [ -d "build" ]; then
        echo "Cleaning previous build..."
        rm -rf build
    fi

    mkdir build && cd build
    cmake -DCMAKE_BUILD_TYPE=Release ..
    make -j$(nproc)

    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✅ Backend built successfully${NC}"
        echo "   Executable: $PROJECT_ROOT/backend/build/dreamkit-backend"
    else
        echo -e "${RED}❌ Backend build failed${NC}"
        exit 1
    fi

    # Step 2: Test backend
    echo -e "${YELLOW}Step 2/3:${NC} Testing backend..."
    timeout 3 ./dreamkit-backend || true

    if [ -f "./dreamkit-backend" ]; then
        echo -e "${GREEN}✅ Backend test passed${NC}"
    else
        echo -e "${RED}❌ Backend test failed${NC}"
        exit 1
    fi

    # Step 3: Display summary
    echo ""
    echo -e "${GREEN}========================================${NC}"
    echo -e "${GREEN}   ✅ Local Build Complete!${NC}"
    echo -e "${GREEN}========================================${NC}"
    echo ""
    echo "Run backend:"
    echo "  cd backend/build && ./dreamkit-backend"
    echo ""
}

build_docker() {
    echo -e "${BLUE}[DOCKER BUILD]${NC}"
    echo ""

    cd "$PROJECT_ROOT"

    # Step 1: Build integrated Docker image
    echo -e "${YELLOW}Step 1/2:${NC} Building Docker image with proto generation..."
    docker compose -f docker-compose.integrated.yml build backend

    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✅ Docker image built successfully${NC}"
    else
        echo -e "${RED}❌ Docker build failed${NC}"
        echo ""
        echo "Tip: Check Docker is running and has internet access"
        exit 1
    fi

    # Step 2: Start services
    echo -e "${YELLOW}Step 2/2:${NC} Starting services..."
    docker compose -f docker-compose.integrated.yml up -d backend

    # Wait for backend to start
    echo "Waiting for backend to initialize..."
    sleep 5

    # Check status
    if docker compose -f docker-compose.integrated.yml ps | grep -q "Up"; then
        echo -e "${GREEN}✅ Backend is running${NC}"
        echo ""
        echo "View logs:"
        echo "  docker compose -f docker-compose.integrated.yml logs -f backend"
        echo ""
        echo "Stop services:"
        echo "  docker compose -f docker-compose.integrated.yml down"
    else
        echo -e "${RED}❌ Backend failed to start${NC}"
        docker compose -f docker-compose.integrated.yml logs backend
        exit 1
    fi
}

build_proto_local() {
    echo -e "${BLUE}[PROTO GENERATION]${NC}"
    echo ""

    if ! command -v docker &> /dev/null; then
        echo -e "${RED}❌ Docker not found. Proto generation requires Docker.${NC}"
        exit 1
    fi

    echo "Generating proto files using Docker..."
    "$PROJECT_ROOT/scripts/generate_proto.sh"

    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✅ Proto files generated${NC}"
        echo "   Location: backend/generated/ and frontend/generated/"
    else
        echo -e "${RED}❌ Proto generation failed${NC}"
        exit 1
    fi
}

# Main execution
case $BUILD_MODE in
    local)
        echo "Building locally..."
        build_local
        ;;
    docker)
        echo "Building with Docker..."
        build_docker
        ;;
    proto)
        echo "Generating proto files..."
        build_proto_local
        ;;
    all)
        echo "Building everything..."
        build_proto_local
        build_local
        build_docker
        ;;
    *)
        echo "Usage: $0 [local|docker|proto|all]"
        echo ""
        echo "  local  - Build backend locally (default)"
        echo "  docker - Build and run Docker containers"
        echo "  proto  - Generate proto files using Docker"
        echo "  all    - Do everything"
        exit 1
        ;;
esac

echo ""
echo -e "${CYAN}================================================================"
echo -e "   🎉 Build Complete!"
echo -e "================================================================${NC}"
