# K3s Deployment Guide

This guide explains how to deploy the camera streaming application to a k3s cluster.

## Overview

K3s is a lightweight Kubernetes distribution, perfect for edge computing and IoT devices. This project provides complete manifests and tooling for deploying both publisher and subscriber components.

## Files

- **k3s-publisher.yaml** - Publisher-only deployment
- **k3s-subscriber.yaml** - Subscriber-only deployment
- **k3s-all.yaml** - Combined publisher and subscriber deployment
- **k3s-deploy.sh** - Helper script for easy deployment management

## Prerequisites

1. **K3s cluster running** - Installation guide: https://docs.k3s.io/
2. **kubectl configured** - Must be able to access your k3s cluster
3. **Docker images built** - Images must be available to k3s
4. **Local image registry or image loading** - For k3s to access your images

### Setup K3s

```bash
# Install k3s on Linux
curl -sfL https://get.k3s.io | sh -

# Set up kubeconfig
export KUBECONFIG=/etc/rancher/k3s/k3s.yaml
sudo chmod 644 /etc/rancher/k3s/k3s.yaml

# Verify cluster is running
kubectl cluster-info
```

### Load Docker Images to K3s

K3s has built-in Docker image support. Load your images one of these ways:

**Option 1: Use k3s containerd directly**
```bash
# Build images
./build_docker.sh

# Import images to k3s
sudo k3s ctr images import <(docker save camera-publisher:latest)
sudo k3s ctr images import <(docker save camera-subscriber:latest)
```

**Option 2: Use local registry**
```bash
# Build and push to registry
docker build -f Dockerfile.publisher -t localhost:5000/camera-publisher:latest .
docker build -f Dockerfile.subscriber -t localhost:5000/camera-subscriber:latest .

# Then update k3s-all.yaml to use registry images
# image: localhost:5000/camera-publisher:latest
```

## Quick Start

### 1. Deploy Everything

```bash
# Deploy using helper script
./k3s-deploy.sh all apply

# Or directly with kubectl
kubectl apply -f k3s-all.yaml
```

### 2. Check Deployment Status

```bash
# Using helper script
./k3s-deploy.sh all status

# Or directly with kubectl
kubectl get pods -n camera-streaming -o wide
kubectl get deployments -n camera-streaming
```

### 3. View Logs

```bash
# Using helper script
./k3s-deploy.sh all logs

# Or directly with kubectl
kubectl logs -n camera-streaming -l component=publisher -f
kubectl logs -n camera-streaming -l component=subscriber -f
```

### 4. Verify Communication

```bash
# Check if pods are running and ready
kubectl get pods -n camera-streaming

# Test inter-pod connectivity
kubectl exec -n camera-streaming -it <publisher-pod> -- bash
```

### 5. Stop Deployment

```bash
# Using helper script
./k3s-deploy.sh all delete

# Or directly with kubectl
kubectl delete -f k3s-all.yaml
```

## Usage Patterns

### Deploy Only Publisher

```bash
./k3s-deploy.sh publisher apply
```

### Deploy Only Subscriber

```bash
./k3s-deploy.sh subscriber apply
```

### Check Specific Component Logs

```bash
# Publisher logs
./k3s-deploy.sh publisher logs

# Subscriber logs
./k3s-deploy.sh subscriber logs
```

### Monitor Live Logs

```bash
kubectl logs -n camera-streaming -f -l component=publisher
kubectl logs -n camera-streaming -f -l component=subscriber
```

## Configuration

### Camera Device Access

For real camera hardware, the manifests mount `/dev`:

```yaml
volumeMounts:
- name: video-devices
  mountPath: /dev
```

To restrict which devices are mounted, edit the manifests:

```yaml
- name: video-devices
  hostPath:
    path: /dev/video0
    type: CharDevice
```

### X11 Display (Optional)

For subscriber GUI on your host:

```yaml
env:
- name: DISPLAY
  value: ":0"
- name: QT_X11_GL_INTEGRATION
  value: "xcb"
volumes:
- name: x11-unix
  hostPath:
    path: /tmp/.X11-unix
    type: DirectoryOrCreate
```

**Note:** Requires X11 forwarding to be configured on the node.

### Resource Limits

Adjust CPU/memory limits in the manifests:

```yaml
resources:
  requests:
    memory: "256Mi"
    cpu: "250m"
  limits:
    memory: "512Mi"
    cpu: "500m"
```

### Node Selection

Deploy to specific nodes:

```yaml
nodeSelector:
  node-type: edge-device
```

Or add node affinity:

```yaml
affinity:
  nodeAffinity:
    requiredDuringSchedulingIgnoredDuringExecution:
      nodeSelectorTerms:
      - matchExpressions:
        - key: kubernetes.io/hostname
          operator: In
          values:
          - node-1
```

## Advanced Topics

### DDS Configuration

The manifests include a ConfigMap with CycloneDDS configuration:

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: cyclonedds-config
data:
  cyclonedds.xml: |
    <!-- DDS configuration here -->
```

Edit this ConfigMap to tune DDS settings:

```bash
kubectl edit configmap -n camera-streaming cyclonedds-config
```

### Multi-Node Deployment

For publisher on one node and subscriber on another:

```bash
# Deploy publisher on node1
kubectl apply -f k3s-publisher.yaml
kubectl patch deployment camera-publisher -n camera-streaming \
  -p '{"spec":{"template":{"spec":{"nodeSelector":{"kubernetes.io/hostname":"node1"}}}}}'

# Deploy subscriber on node2
kubectl apply -f k3s-subscriber.yaml
kubectl patch deployment camera-subscriber -n camera-streaming \
  -p '{"spec":{"template":{"spec":{"nodeSelector":{"kubernetes.io/hostname":"node2"}}}}}'
```

### Persistent Storage

Add volume for caching or logging:

```yaml
volumes:
- name: storage
  persistentVolumeClaim:
    claimName: camera-streaming-pvc
```

Create PVC:

```bash
kubectl apply -f - << EOF
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: camera-streaming-pvc
  namespace: camera-streaming
spec:
  accessModes:
    - ReadWriteOnce
  resources:
    requests:
      storage: 10Gi
EOF
```

### Scaling

Scale deployments:

```bash
# Run multiple subscriber instances
kubectl scale deployment camera-subscriber --replicas=3 -n camera-streaming

# Check status
kubectl get pods -n camera-streaming
```

## Troubleshooting

### Pods Not Starting

```bash
# Check pod status
kubectl describe pod -n camera-streaming <pod-name>

# Check events
kubectl get events -n camera-streaming

# Check logs
kubectl logs -n camera-streaming <pod-name>
```

### Image Not Found

```bash
# List available images
sudo k3s ctr images ls

# Load image if missing
sudo k3s ctr images import <(docker save camera-publisher:latest)
```

### Network Issues

```bash
# Test DNS
kubectl run -it --rm debug --image=busybox --restart=Never -- sh
/ # nslookup camera-publisher-service.camera-streaming.svc.cluster.local

# Test connectivity between pods
kubectl exec -n camera-streaming <pod1> -- nc -zv camera-publisher-service 7400
```

### Camera Device Not Found

```bash
# Check if device exists on node
ls -la /dev/video*

# Check if device is mounted in container
kubectl exec -n camera-streaming <pod-name> -- ls -la /dev/video*
```

### Display Not Showing

```bash
# Verify X11 socket is available
ls -la /tmp/.X11-unix/

# Allow docker/k3s to access X11
xhost +local:docker

# Check X11 mount in container
kubectl exec -n camera-streaming <subscriber-pod> -- ls -la /tmp/.X11-unix/
```

## Performance Tuning

### DDS Optimization

Edit the cyclonedds.xml ConfigMap:

```yaml
<Domain id="any">
    <Internal>
        <HeartbeatInterval>100ms</HeartbeatInterval>
        <ResendPeriod>100ms</ResendPeriod>
    </Internal>
</Domain>
```

Lower values = faster communication but higher CPU usage.

### Network Optimization

Use host network mode for low latency:

```yaml
spec:
  template:
    spec:
      hostNetwork: true
```

**Note:** May require elevated privileges.

### CPU/Memory Optimization

Monitor resource usage:

```bash
kubectl top pods -n camera-streaming
```

Adjust limits based on actual usage.

## Production Checklist

- [ ] K3s cluster is running and stable
- [ ] Images are built and loaded to registry
- [ ] kubectl can access the cluster
- [ ] DDS configuration is appropriate for your network
- [ ] Resource limits are set appropriately
- [ ] Node selectors are configured if needed
- [ ] Persistent storage is set up for logging/caching
- [ ] Monitoring/logging is configured
- [ ] Security policies are in place
- [ ] Health checks are working

## Related Documentation

- [README.md](README.md) - Project overview
- [DEPLOYMENT.md](DEPLOYMENT.md) - Docker Compose deployment
- [TESTING_GUIDE.md](TESTING_GUIDE.md) - Testing procedures
- K3s Official Docs: https://docs.k3s.io/
- Kubernetes Official Docs: https://kubernetes.io/docs/
