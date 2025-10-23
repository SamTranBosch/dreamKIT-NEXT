#!/bin/bash

# K3s deployment script for camera streaming system
# Deploys publisher, subscriber, or both to k3s cluster

set -e

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

# Default values
MANIFEST="k3s-all.yaml"
ACTION="apply"

show_usage() {
    cat << EOF
Usage: ./k3s-deploy.sh [COMPONENT] [ACTION] [OPTIONS]

Components:
    publisher   Deploy only the publisher
    subscriber  Deploy only the subscriber
    all         Deploy both publisher and subscriber (default)

Actions:
    apply       Apply manifests (default)
    delete      Delete manifests
    status      Show deployment status
    logs        Show pod logs

Options:
    -h, --help  Show this help message

Examples:
    ./k3s-deploy.sh                     # Deploy all with default manifest
    ./k3s-deploy.sh publisher apply     # Deploy only publisher
    ./k3s-deploy.sh all delete          # Delete all deployments
    ./k3s-deploy.sh all status          # Show status
    ./k3s-deploy.sh subscriber logs     # Show subscriber logs

Prerequisites:
    - k3s cluster running and configured
    - kubectl configured and accessible
    - Docker images built and available (camera-publisher, camera-subscriber)

EOF
}

# Parse arguments
COMPONENT="all"
while [[ $# -gt 0 ]]; do
    case $1 in
        publisher|subscriber|all)
            COMPONENT="$1"
            shift
            ;;
        apply|delete|status|logs)
            ACTION="$1"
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

# Check kubectl is available
if ! command -v kubectl &> /dev/null; then
    echo -e "${RED}Error: kubectl is not installed${NC}"
    exit 1
fi

# Select manifest based on component
case "$COMPONENT" in
    publisher)
        MANIFEST="k3s-publisher.yaml"
        DESCRIPTION="Publisher"
        ;;
    subscriber)
        MANIFEST="k3s-subscriber.yaml"
        DESCRIPTION="Subscriber"
        ;;
    all)
        MANIFEST="k3s-all.yaml"
        DESCRIPTION="All components"
        ;;
esac

# Check manifest exists
if [ ! -f "$MANIFEST" ]; then
    echo -e "${RED}Error: $MANIFEST not found${NC}"
    exit 1
fi

echo -e "${BLUE}================================${NC}"
echo -e "${BLUE}K3s Camera Streaming Deployment${NC}"
echo -e "${BLUE}Component: ${YELLOW}$DESCRIPTION${NC}"
echo -e "${BLUE}Action: ${YELLOW}${ACTION}${NC}"
echo -e "${BLUE}================================${NC}"
echo ""

# Execute action
case "$ACTION" in
    apply)
        echo "Applying manifest: $MANIFEST"
        kubectl apply -f "$MANIFEST"
        echo ""
        echo -e "${GREEN}✓ Deployment applied successfully!${NC}"
        echo ""
        echo "Monitor deployment with:"
        echo "  kubectl get pods -n camera-streaming"
        echo "  kubectl logs -n camera-streaming -f <pod-name>"
        echo ""
        ;;
    delete)
        echo "Deleting deployment from manifest: $MANIFEST"
        kubectl delete -f "$MANIFEST" --ignore-not-found=true
        echo ""
        echo -e "${GREEN}✓ Deployment deleted successfully!${NC}"
        echo ""
        ;;
    status)
        echo "Deployment Status:"
        echo ""
        kubectl get pods -n camera-streaming -o wide
        echo ""
        echo "Detailed Status:"
        kubectl get deployments -n camera-streaming -o wide
        echo ""
        ;;
    logs)
        echo "Recent logs from $DESCRIPTION:"
        echo ""
        case "$COMPONENT" in
            publisher)
                kubectl logs -n camera-streaming -l component=publisher --tail=50
                ;;
            subscriber)
                kubectl logs -n camera-streaming -l component=subscriber --tail=50
                ;;
            all)
                echo "Publisher logs:"
                kubectl logs -n camera-streaming -l component=publisher --tail=20
                echo ""
                echo "Subscriber logs:"
                kubectl logs -n camera-streaming -l component=subscriber --tail=20
                ;;
        esac
        echo ""
        ;;
    *)
        echo -e "${RED}Error: Unknown action '$ACTION'${NC}"
        show_usage
        exit 1
        ;;
esac
