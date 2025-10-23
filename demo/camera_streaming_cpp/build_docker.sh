#!/bin/bash

# Docker build script for C++ DDS Camera Streaming System
# This script builds the base image and then builds publisher and subscriber images

set -e

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Default values
BUILD_BASE=true
BUILD_PUBLISHER=true
BUILD_SUBSCRIBER=true
BUILD_ALL=true
PUSH_IMAGES=false
REGISTRY=""

# Print colored output
print_header() {
    echo -e "${BLUE}================================${NC}"
    echo -e "${BLUE}$1${NC}"
    echo -e "${BLUE}================================${NC}"
}

print_success() {
    echo -e "${GREEN}✓ $1${NC}"
}

print_error() {
    echo -e "${RED}✗ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠ $1${NC}"
}

# Show usage
show_usage() {
    cat << EOF
Usage: ./build_docker.sh [OPTIONS]

Options:
    -h, --help              Show this help message
    -a, --all               Build all images (default)
    -b, --base              Build only base image
    -p, --publisher         Build only publisher image
    -s, --subscriber        Build only subscriber image
    -skip-base              Skip base image rebuild (use existing)
    --push                  Push images to registry after build
    --registry REGISTRY     Docker registry URL (e.g., docker.io/username)
    --no-cache              Build without using cache
    --dry-run               Show what would be built without building

Examples:
    ./build_docker.sh                    # Build all images
    ./build_docker.sh --base             # Build only base image
    ./build_docker.sh -p -s              # Build publisher and subscriber
    ./build_docker.sh --skip-base -p -s  # Build apps without rebuilding base
    ./build_docker.sh --registry myregistry --push  # Build and push all images

EOF
}

# Parse command line arguments
parse_args() {
    BUILD_ALL=false
    BUILD_BASE=false
    BUILD_PUBLISHER=false
    BUILD_SUBSCRIBER=false

    while [[ $# -gt 0 ]]; do
        case $1 in
            -h|--help)
                show_usage
                exit 0
                ;;
            -a|--all)
                BUILD_ALL=true
                BUILD_BASE=true
                BUILD_PUBLISHER=true
                BUILD_SUBSCRIBER=true
                shift
                ;;
            -b|--base)
                BUILD_BASE=true
                shift
                ;;
            -p|--publisher)
                BUILD_PUBLISHER=true
                shift
                ;;
            -s|--subscriber)
                BUILD_SUBSCRIBER=true
                shift
                ;;
            --skip-base)
                BUILD_BASE=false
                shift
                ;;
            --push)
                PUSH_IMAGES=true
                shift
                ;;
            --registry)
                REGISTRY="$2"
                shift 2
                ;;
            --no-cache)
                NO_CACHE="--no-cache"
                shift
                ;;
            --dry-run)
                DRY_RUN=true
                shift
                ;;
            *)
                echo "Unknown option: $1"
                show_usage
                exit 1
                ;;
        esac
    done

    # Default to all if nothing specified
    if [ "$BUILD_ALL" = false ] && [ "$BUILD_BASE" = false ] && [ "$BUILD_PUBLISHER" = false ] && [ "$BUILD_SUBSCRIBER" = false ]; then
        BUILD_BASE=true
        BUILD_PUBLISHER=true
        BUILD_SUBSCRIBER=true
    fi
}

# Check dependencies
check_dependencies() {
    print_header "Checking Dependencies"

    if ! command -v docker &> /dev/null; then
        print_error "Docker is not installed"
        exit 1
    fi
    print_success "Docker found"

    if ! docker ps &> /dev/null; then
        print_error "Docker daemon is not running"
        exit 1
    fi
    print_success "Docker daemon is running"

    if [ ! -f "Dockerfile.cyclonedds-base" ]; then
        print_error "Dockerfile.cyclonedds-base not found"
        exit 1
    fi
    print_success "Dockerfile.cyclonedds-base found"

    if [ ! -f "Dockerfile.publisher" ]; then
        print_error "Dockerfile.publisher not found"
        exit 1
    fi
    print_success "Dockerfile.publisher found"

    if [ ! -f "Dockerfile.subscriber" ]; then
        print_error "Dockerfile.subscriber not found"
        exit 1
    fi
    print_success "Dockerfile.subscriber found"

    if [ ! -d "idl" ]; then
        print_error "idl directory not found"
        exit 1
    fi
    print_success "idl directory found"

    if [ ! -d "publisher" ]; then
        print_error "publisher directory not found"
        exit 1
    fi
    print_success "publisher directory found"

    if [ ! -d "subscriber" ]; then
        print_error "subscriber directory not found"
        exit 1
    fi
    print_success "subscriber directory found"

    if [ ! -f "CMakeLists.txt" ]; then
        print_error "CMakeLists.txt not found"
        exit 1
    fi
    print_success "CMakeLists.txt found"

    echo ""
}

# Build base image
build_base_image() {
    print_header "Building CycloneDDS Base Image"

    if [ "$DRY_RUN" = true ]; then
        echo "Would run: docker build $NO_CACHE -f Dockerfile.cyclonedds-base -t cyclonedds-base:latest ."
        return 0
    fi

    if docker image inspect cyclonedds-base:latest &> /dev/null; then
        print_warning "Base image 'cyclonedds-base:latest' already exists"
        read -p "Do you want to rebuild it? (y/n) " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            print_success "Skipping base image rebuild"
            return 0
        fi
    fi

    echo "Starting Docker build..."
    if docker build $NO_CACHE -f Dockerfile.cyclonedds-base -t cyclonedds-base:latest .; then
        print_success "Base image built successfully"
        echo "Image: cyclonedds-base:latest"
        docker images | grep cyclonedds-base
    else
        print_error "Failed to build base image"
        exit 1
    fi
    echo ""
}

# Build publisher image
build_publisher_image() {
    print_header "Building Publisher Image"

    if [ "$DRY_RUN" = true ]; then
        echo "Would run: docker build $NO_CACHE -f Dockerfile.publisher -t camera-publisher:latest ."
        return 0
    fi

    # Check if base image exists
    if ! docker image inspect cyclonedds-base:latest &> /dev/null; then
        print_error "Base image 'cyclonedds-base:latest' not found"
        print_warning "Please build base image first: ./build_docker.sh --base"
        exit 1
    fi

    echo "Starting Docker build..."
    if docker build $NO_CACHE -f Dockerfile.publisher -t camera-publisher:latest .; then
        print_success "Publisher image built successfully"
        echo "Image: camera-publisher:latest"
        docker images | grep camera-publisher
    else
        print_error "Failed to build publisher image"
        exit 1
    fi
    echo ""
}

# Build subscriber image
build_subscriber_image() {
    print_header "Building Subscriber Image"

    if [ "$DRY_RUN" = true ]; then
        echo "Would run: docker build $NO_CACHE -f Dockerfile.subscriber -t camera-subscriber:latest ."
        return 0
    fi

    # Check if base image exists
    if ! docker image inspect cyclonedds-base:latest &> /dev/null; then
        print_error "Base image 'cyclonedds-base:latest' not found"
        print_warning "Please build base image first: ./build_docker.sh --base"
        exit 1
    fi

    echo "Starting Docker build..."
    if docker build $NO_CACHE -f Dockerfile.subscriber -t camera-subscriber:latest .; then
        print_success "Subscriber image built successfully"
        echo "Image: camera-subscriber:latest"
        docker images | grep camera-subscriber
    else
        print_error "Failed to build subscriber image"
        exit 1
    fi
    echo ""
}

# Tag and push images
push_images() {
    if [ "$PUSH_IMAGES" = false ]; then
        return 0
    fi

    if [ -z "$REGISTRY" ]; then
        print_warning "No registry specified, skipping push"
        return 0
    fi

    print_header "Pushing Images to Registry"

    if [ "$BUILD_PUBLISHER" = true ]; then
        echo "Pushing publisher image..."
        docker tag camera-publisher:latest $REGISTRY/camera-publisher:latest
        if docker push $REGISTRY/camera-publisher:latest; then
            print_success "Publisher image pushed"
        else
            print_error "Failed to push publisher image"
            exit 1
        fi
    fi

    if [ "$BUILD_SUBSCRIBER" = true ]; then
        echo "Pushing subscriber image..."
        docker tag camera-subscriber:latest $REGISTRY/camera-subscriber:latest
        if docker push $REGISTRY/camera-subscriber:latest; then
            print_success "Subscriber image pushed"
        else
            print_error "Failed to push subscriber image"
            exit 1
        fi
    fi

    echo ""
}

# Show final status
show_status() {
    print_header "Build Summary"

    echo "Built images:"
    if [ "$BUILD_BASE" = true ]; then
        echo "  ✓ cyclonedds-base:latest"
    fi
    if [ "$BUILD_PUBLISHER" = true ]; then
        echo "  ✓ camera-publisher:latest"
    fi
    if [ "$BUILD_SUBSCRIBER" = true ]; then
        echo "  ✓ camera-subscriber:latest"
    fi

    echo ""
    echo "Next steps:"
    if [ "$BUILD_PUBLISHER" = true ] || [ "$BUILD_SUBSCRIBER" = true ]; then
        echo "  1. Run with docker-compose:"
        echo "     docker compose up"
        echo ""
        echo "  2. Check logs:"
        echo "     docker compose logs -f"
        echo ""
        echo "  3. Stop containers:"
        echo "     docker compose down"
    fi

    echo ""
}

# Main execution
main() {
    parse_args "$@"

    echo ""
    print_header "C++ DDS Camera Streaming - Docker Build"
    echo ""

    check_dependencies

    if [ "$DRY_RUN" = true ]; then
        print_header "DRY RUN MODE"
        echo ""
    fi

    if [ "$BUILD_BASE" = true ]; then
        build_base_image
    fi

    if [ "$BUILD_PUBLISHER" = true ]; then
        build_publisher_image
    fi

    if [ "$BUILD_SUBSCRIBER" = true ]; then
        build_subscriber_image
    fi

    push_images

    show_status

    if [ "$DRY_RUN" = true ]; then
        print_header "DRY RUN COMPLETE"
    else
        print_success "All builds completed successfully!"
    fi

    echo ""
}

main "$@"
