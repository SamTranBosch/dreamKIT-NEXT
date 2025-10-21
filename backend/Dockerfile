# dreamKIT Backend Dockerfile
# Multi-stage build for optimized image size
# Target platform: NVIDIA Jetson Orin (ARM64)

# Stage 1: Build environment
FROM nvcr.io/nvidia/l4t-base:r35.3.1 AS builder

# Install build dependencies
RUN apt-get update && apt-get install -y \
    build-essential \
    cmake \
    git \
    pkg-config \
    libprotobuf-dev \
    protobuf-compiler \
    libgrpc++-dev \
    libgrpc-dev \
    libyaml-cpp-dev \
    libspdlog-dev \
    libv4l-dev \
    libasound2-dev \
    libpulse-dev \
    libbluetooth-dev \
    libusb-1.0-0-dev \
    && rm -rf /var/lib/apt/lists/*

# Set working directory
WORKDIR /build

# Copy proto files
COPY proto/ /build/proto/

# Copy backend source
COPY backend/ /build/backend/

# Build backend
WORKDIR /build/backend/build
RUN cmake -DCMAKE_BUILD_TYPE=Release \
          -DCMAKE_INSTALL_PREFIX=/usr/local \
          .. && \
    make -j$(nproc) && \
    make install

# Stage 2: Runtime environment
FROM nvcr.io/nvidia/l4t-base:r35.3.1

# Install runtime dependencies
RUN apt-get update && apt-get install -y \
    libprotobuf23 \
    libgrpc++1 \
    libyaml-cpp0.6 \
    libspdlog1 \
    v4l-utils \
    alsa-utils \
    pulseaudio \
    bluez \
    libusb-1.0-0 \
    && rm -rf /var/lib/apt/lists/*

# Create non-root user
RUN useradd -m -u 1000 -s /bin/bash dreamkit && \
    mkdir -p /etc/dreamkit /var/log/dreamkit && \
    chown -R dreamkit:dreamkit /etc/dreamkit /var/log/dreamkit

# Copy built binaries from builder
COPY --from=builder /usr/local/bin/dreamkit-backend /usr/local/bin/
COPY --from=builder /build/backend/config /etc/dreamkit/

# Set permissions for hardware access
RUN usermod -a -G video,audio,bluetooth dreamkit

# Switch to non-root user
USER dreamkit
WORKDIR /home/dreamkit

# Expose gRPC port
EXPOSE 50051

# Health check
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
    CMD grpc_health_probe -addr=localhost:50051 || exit 1

# Entry point
ENTRYPOINT ["/usr/local/bin/dreamkit-backend"]
CMD ["/etc/dreamkit/server_config.yaml"]
