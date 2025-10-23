#!/bin/bash

# Docker Compose helper script for C++ DDS Camera Streaming System
# Simplifies common docker-compose operations

set -e

# Color codes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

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

print_info() {
    echo -e "${BLUE}ℹ $1${NC}"
}

show_usage() {
    cat << EOF
Usage: ./docker_compose_helper.sh [COMMAND] [OPTIONS]

Commands:
    build               Build all images (publisher, subscriber)
    build-base          Build base image only
    up                  Start all services
    down                Stop all services
    logs                Show logs from all services
    logs-pub            Show publisher logs
    logs-sub            Show subscriber logs
    status              Show service status
    test                Build and run tests (10 seconds)
    clean               Stop and remove all containers, networks, volumes
    restart             Restart all services
    bash-pub            Open bash in publisher container
    bash-sub            Open bash in subscriber container

Options for 'logs':
    -f, --follow        Follow log output
    -n NUM              Show last NUM lines

Examples:
    ./docker_compose_helper.sh build           # Build all images
    ./docker_compose_helper.sh up              # Start services
    ./docker_compose_helper.sh logs -f         # Follow logs
    ./docker_compose_helper.sh test            # Run quick test
    ./docker_compose_helper.sh bash-pub        # Shell into publisher
    ./docker_compose_helper.sh clean           # Clean up everything

EOF
}

check_docker() {
    if ! command -v docker &> /dev/null; then
        print_error "Docker is not installed"
        exit 1
    fi

    if ! docker ps &> /dev/null; then
        print_error "Docker daemon is not running"
        exit 1
    fi
}

check_docker_compose() {
    if ! command -v docker-compose &> /dev/null && ! docker compose version &> /dev/null; then
        print_error "Docker Compose is not installed"
        exit 1
    fi
}

build_images() {
    print_header "Building Docker Images"
    check_docker_compose

    if docker compose build; then
        print_success "All images built successfully"
    else
        print_error "Failed to build images"
        exit 1
    fi
    echo ""
}

build_base() {
    print_header "Building Base Image"
    check_docker

    if ./build_docker.sh --base; then
        print_success "Base image built successfully"
    else
        print_error "Failed to build base image"
        exit 1
    fi
    echo ""
}

start_services() {
    print_header "Starting Services"
    check_docker_compose

    if docker compose up -d; then
        print_success "Services started"
        echo ""
        print_info "Publisher: camera_publisher_cpp"
        print_info "Subscriber: camera_subscriber_cpp"
        echo ""
        echo "View logs with: docker compose logs -f"
    else
        print_error "Failed to start services"
        exit 1
    fi
    echo ""
}

stop_services() {
    print_header "Stopping Services"
    check_docker_compose

    if docker compose down; then
        print_success "Services stopped"
    else
        print_error "Failed to stop services"
        exit 1
    fi
    echo ""
}

show_logs() {
    print_header "Service Logs"
    check_docker_compose

    local follow=""
    local lines=""

    while [[ $# -gt 0 ]]; do
        case $1 in
            -f|--follow)
                follow="-f"
                shift
                ;;
            -n)
                lines="--tail $2"
                shift 2
                ;;
            *)
                shift
                ;;
        esac
    done

    docker compose logs $follow $lines
}

show_logs_publisher() {
    print_header "Publisher Logs"
    check_docker_compose

    local follow=""
    while [[ $# -gt 0 ]]; do
        case $1 in
            -f|--follow)
                follow="-f"
                shift
                ;;
            *)
                shift
                ;;
        esac
    done

    docker compose logs $follow camera_publisher_cpp
}

show_logs_subscriber() {
    print_header "Subscriber Logs"
    check_docker_compose

    local follow=""
    while [[ $# -gt 0 ]]; do
        case $1 in
            -f|--follow)
                follow="-f"
                shift
                ;;
            *)
                shift
                ;;
        esac
    done

    docker compose logs $follow camera_subscriber_cpp
}

show_status() {
    print_header "Service Status"
    check_docker_compose

    docker compose ps
    echo ""
}

run_test() {
    print_header "Running System Test"
    check_docker

    # Build images
    print_info "Building images..."
    if ! docker compose build; then
        print_error "Failed to build images"
        exit 1
    fi

    # Start services
    print_info "Starting services..."
    if ! docker compose up -d; then
        print_error "Failed to start services"
        exit 1
    fi

    # Wait for services to stabilize
    print_info "Waiting for services to stabilize (5 seconds)..."
    sleep 5

    # Check status
    print_info "Checking service status..."
    docker compose ps

    # Show logs
    echo ""
    print_info "Recent logs:"
    docker compose logs --tail 20

    # Run for 10 seconds
    print_info "Running test for 10 seconds..."
    sleep 10

    # Show final logs
    echo ""
    print_info "Final logs:"
    docker compose logs --tail 30

    # Stop services
    print_info "Stopping services..."
    docker compose down

    print_success "Test completed"
    echo ""
}

clean_all() {
    print_header "Cleaning Up"
    check_docker_compose

    read -p "This will remove all containers, networks, and volumes. Continue? (y/n) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        print_info "Cleanup cancelled"
        return 0
    fi

    print_info "Stopping services..."
    docker compose down -v 2>/dev/null || true

    print_info "Removing images..."
    docker rmi camera-publisher:latest 2>/dev/null || true
    docker rmi camera-subscriber:latest 2>/dev/null || true

    print_success "Cleanup completed"
    echo ""
}

restart_services() {
    print_header "Restarting Services"
    check_docker_compose

    if docker compose restart; then
        print_success "Services restarted"
        docker compose ps
    else
        print_error "Failed to restart services"
        exit 1
    fi
    echo ""
}

bash_publisher() {
    print_header "Opening Publisher Shell"
    check_docker_compose

    # Check if container is running
    if ! docker compose ps camera_publisher_cpp 2>/dev/null | grep -q "Up"; then
        print_error "Publisher container is not running"
        print_info "Start it with: ./docker_compose_helper.sh up"
        exit 1
    fi

    docker compose exec camera_publisher_cpp /bin/bash
}

bash_subscriber() {
    print_header "Opening Subscriber Shell"
    check_docker_compose

    # Check if container is running
    if ! docker compose ps camera_subscriber_cpp 2>/dev/null | grep -q "Up"; then
        print_error "Subscriber container is not running"
        print_info "Start it with: ./docker_compose_helper.sh up"
        exit 1
    fi

    docker compose exec camera_subscriber_cpp /bin/bash
}

main() {
    if [ $# -eq 0 ]; then
        show_usage
        exit 0
    fi

    local command=$1
    shift

    case "$command" in
        build)
            build_images
            ;;
        build-base)
            build_base
            ;;
        up)
            start_services
            ;;
        down)
            stop_services
            ;;
        logs)
            show_logs "$@"
            ;;
        logs-pub)
            show_logs_publisher "$@"
            ;;
        logs-sub)
            show_logs_subscriber "$@"
            ;;
        status)
            show_status
            ;;
        test)
            run_test
            ;;
        clean)
            clean_all
            ;;
        restart)
            restart_services
            ;;
        bash-pub)
            bash_publisher
            ;;
        bash-sub)
            bash_subscriber
            ;;
        -h|--help|help)
            show_usage
            ;;
        *)
            echo "Unknown command: $command"
            echo ""
            show_usage
            exit 1
            ;;
    esac
}

main "$@"
