#!/bin/bash
# dreamKIT Build Script
# Builds both backend and frontend projects

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Functions
log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Script configuration
PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BUILD_TYPE="${BUILD_TYPE:-Release}"
PARALLEL_JOBS="${PARALLEL_JOBS:-$(nproc)}"
BUILD_BACKEND="${BUILD_BACKEND:-true}"
BUILD_FRONTEND="${BUILD_FRONTEND:-true}"
USE_DOCKER="${USE_DOCKER:-false}"

# Print configuration
echo "=================================================="
echo "   dreamKIT Build System"
echo "=================================================="
log_info "Project root: $PROJECT_ROOT"
log_info "Build type: $BUILD_TYPE"
log_info "Parallel jobs: $PARALLEL_JOBS"
log_info "Build backend: $BUILD_BACKEND"
log_info "Build frontend: $BUILD_FRONTEND"
log_info "Use Docker: $USE_DOCKER"
echo "=================================================="

# Build with Docker
build_with_docker() {
    log_info "Building with Docker Compose..."

    cd "$PROJECT_ROOT"

    if [ "$BUILD_BACKEND" = "true" ]; then
        log_info "Building backend container..."
        docker compose build backend
        log_success "Backend container built successfully"
    fi

    if [ "$BUILD_FRONTEND" = "true" ]; then
        log_info "Building frontend container..."
        docker compose build frontend
        log_success "Frontend container built successfully"
    fi

    log_success "All containers built successfully"
}

# Build backend locally
build_backend() {
    log_info "Building backend..."

    cd "$PROJECT_ROOT/backend"

    # Create build directory
    rm -rf build
    mkdir -p build
    cd build

    # Configure with CMake
    log_info "Configuring backend with CMake..."
    cmake -DCMAKE_BUILD_TYPE="$BUILD_TYPE" \
          -DCMAKE_EXPORT_COMPILE_COMMANDS=ON \
          ..

    # Build
    log_info "Compiling backend (using $PARALLEL_JOBS jobs)..."
    make -j"$PARALLEL_JOBS"

    # Install (optional)
    # sudo make install

    log_success "Backend built successfully: $PROJECT_ROOT/backend/build/dreamkit-backend"
}

# Build frontend locally
build_frontend() {
    log_info "Building frontend..."

    cd "$PROJECT_ROOT/frontend"

    # Create build directory
    rm -rf build
    mkdir -p build
    cd build

    # Configure with CMake
    log_info "Configuring frontend with CMake..."
    cmake -DCMAKE_BUILD_TYPE="$BUILD_TYPE" \
          -DCMAKE_EXPORT_COMPILE_COMMANDS=ON \
          ..

    # Build
    log_info "Compiling frontend (using $PARALLEL_JOBS jobs)..."
    make -j"$PARALLEL_JOBS"

    # Install (optional)
    # sudo make install

    log_success "Frontend built successfully: $PROJECT_ROOT/frontend/build/dreamkit-frontend"
}

# Generate proto files
generate_proto() {
    log_info "Generating gRPC/Protobuf files..."

    PROTO_DIR="$PROJECT_ROOT/proto"
    PROTO_FILE="$PROTO_DIR/services.proto"

    if [ ! -f "$PROTO_FILE" ]; then
        log_error "Proto file not found: $PROTO_FILE"
        exit 1
    fi

    # Backend proto generation (handled by CMake)
    # Frontend proto generation (handled by CMake)

    log_success "Proto files will be generated during build"
}

# Run tests
run_tests() {
    log_info "Running tests..."

    if [ "$BUILD_BACKEND" = "true" ] && [ -d "$PROJECT_ROOT/backend/build" ]; then
        log_info "Running backend tests..."
        cd "$PROJECT_ROOT/backend/build"
        ctest --output-on-failure
        log_success "Backend tests passed"
    fi

    if [ "$BUILD_FRONTEND" = "true" ] && [ -d "$PROJECT_ROOT/frontend/build" ]; then
        log_info "Running frontend tests..."
        cd "$PROJECT_ROOT/frontend/build"
        ctest --output-on-failure
        log_success "Frontend tests passed"
    fi
}

# Clean build artifacts
clean() {
    log_info "Cleaning build artifacts..."

    rm -rf "$PROJECT_ROOT/backend/build"
    rm -rf "$PROJECT_ROOT/frontend/build"

    log_success "Build artifacts cleaned"
}

# Main execution
main() {
    # Parse arguments
    while [[ $# -gt 0 ]]; do
        case $1 in
            --docker)
                USE_DOCKER=true
                shift
                ;;
            --debug)
                BUILD_TYPE=Debug
                shift
                ;;
            --release)
                BUILD_TYPE=Release
                shift
                ;;
            --backend-only)
                BUILD_BACKEND=true
                BUILD_FRONTEND=false
                shift
                ;;
            --frontend-only)
                BUILD_BACKEND=false
                BUILD_FRONTEND=true
                shift
                ;;
            --clean)
                clean
                exit 0
                ;;
            --test)
                run_tests
                exit 0
                ;;
            --help)
                echo "Usage: $0 [OPTIONS]"
                echo ""
                echo "Options:"
                echo "  --docker           Build using Docker (default: local build)"
                echo "  --debug            Build in Debug mode"
                echo "  --release          Build in Release mode (default)"
                echo "  --backend-only     Build only backend"
                echo "  --frontend-only    Build only frontend"
                echo "  --clean            Clean build artifacts"
                echo "  --test             Run tests"
                echo "  --help             Show this help message"
                echo ""
                echo "Environment variables:"
                echo "  BUILD_TYPE         Debug or Release (default: Release)"
                echo "  PARALLEL_JOBS      Number of parallel build jobs (default: nproc)"
                exit 0
                ;;
            *)
                log_error "Unknown option: $1"
                exit 1
                ;;
        esac
    done

    # Execute build
    if [ "$USE_DOCKER" = "true" ]; then
        build_with_docker
    else
        # Generate proto files
        generate_proto

        # Build backend
        if [ "$BUILD_BACKEND" = "true" ]; then
            build_backend
        fi

        # Build frontend
        if [ "$BUILD_FRONTEND" = "true" ]; then
            build_frontend
        fi

        log_success "Build completed successfully!"
        echo ""
        log_info "To run the system:"
        if [ "$BUILD_BACKEND" = "true" ]; then
            echo "  Backend:  $PROJECT_ROOT/backend/build/dreamkit-backend"
        fi
        if [ "$BUILD_FRONTEND" = "true" ]; then
            echo "  Frontend: $PROJECT_ROOT/frontend/build/dreamkit-frontend backend:50051"
        fi
        echo ""
        log_info "Or use Docker Compose:"
        echo "  docker compose up -d"
    fi
}

# Run main
main "$@"
