# dreamKIT Frontend Dockerfile
# Multi-stage build for Qt6 application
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
    qt6-base-dev \
    qt6-declarative-dev \
    qt6-multimedia-dev \
    qt6-webengine-dev \
    qt6-3d-dev \
    qt6-bluetooth-dev \
    qt6-positioning-dev \
    qml6-module-qtquick-controls \
    qml6-module-qtquick-layouts \
    qml6-module-qtquick-dialogs \
    libgl1-mesa-dev \
    libgles2-mesa-dev \
    libegl1-mesa-dev \
    libxkbcommon-dev \
    libinput-dev \
    libgbm-dev \
    && rm -rf /var/lib/apt/lists/*

# Set working directory
WORKDIR /build

# Copy proto files
COPY proto/ /build/proto/

# Copy frontend source
COPY frontend/ /build/frontend/

# Build frontend
WORKDIR /build/frontend/build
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
    qt6-base-dev-tools \
    qt6-declarative-dev \
    qt6-multimedia-dev \
    qt6-webengine-dev \
    qml6-module-qtquick-controls \
    qml6-module-qtquick-layouts \
    qml6-module-qtmultimedia \
    qml6-module-qtwebengine \
    qml6-module-qt3d \
    libgles2 \
    libegl1 \
    libxkbcommon0 \
    libinput10 \
    libgbm1 \
    fontconfig \
    fonts-roboto \
    x11-xserver-utils \
    && rm -rf /var/lib/apt/lists/*

# Create non-root user
RUN useradd -m -u 1000 -s /bin/bash dreamkit && \
    mkdir -p /home/dreamkit/.config && \
    chown -R dreamkit:dreamkit /home/dreamkit

# Copy built binaries from builder
COPY --from=builder /usr/local/bin/dreamkit-frontend /usr/local/bin/
COPY --from=builder /usr/local/share/dreamkit /usr/local/share/dreamkit

# Set permissions for display access
RUN usermod -a -G video,render dreamkit

# Switch to non-root user
USER dreamkit
WORKDIR /home/dreamkit

# Environment variables
ENV QT_QPA_PLATFORM=eglfs
ENV QT_QPA_EGLFS_ALWAYS_SET_MODE=1
ENV QT_QPA_EGLFS_PHYSICAL_WIDTH=344
ENV QT_QPA_EGLFS_PHYSICAL_HEIGHT=194
ENV QT_QUICK_CONTROLS_STYLE=Material
ENV QT_QUICK_CONTROLS_MATERIAL_THEME=Dark
ENV QT_QUICK_CONTROLS_MATERIAL_PRIMARY=#6750A4
ENV QT_QUICK_CONTROLS_MATERIAL_ACCENT=#7D5260

# Expose web UI port (optional)
EXPOSE 8080

# Health check
HEALTHCHECK --interval=30s --timeout=5s --start-period=30s --retries=3 \
    CMD pgrep -f dreamkit-frontend || exit 1

# Entry point
ENTRYPOINT ["/usr/local/bin/dreamkit-frontend"]
CMD ["backend:50051"]
