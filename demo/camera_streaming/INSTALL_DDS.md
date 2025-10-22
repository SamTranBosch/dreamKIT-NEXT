# Installing CycloneDDS

CycloneDDS requires the C library to be installed before the Python bindings.

## Option 1: Install CycloneDDS C Library

```bash
# Install dependencies
sudo apt-get update
sudo apt-get install -y cmake git build-essential

# Clone and build CycloneDDS
git clone https://github.com/eclipse-cyclonedds/cyclonedds.git
cd cyclonedds
mkdir build && cd build
cmake -DCMAKE_INSTALL_PREFIX=/usr/local ..
cmake --build .
sudo cmake --install .

# Install Python bindings
pip install cyclonedds
```

## Option 2: Use Pre-built Packages (Ubuntu/Debian)

```bash
# Add Eclipse IoT repository (if available for your Ubuntu version)
# Then install
sudo apt-get install cyclonedds

# Install Python bindings
pip install cyclonedds
```

## Option 3: Use Alternative - ZeroMQ (Recommended for Quick Start)

ZeroMQ is easier to install and provides similar pub/sub functionality:

```bash
pip install pyzmq
```

See `camera_publisher_zmq.py` and `camera_subscriber_zmq.py` for ZeroMQ implementation.

## Verify Installation

```bash
# Test CycloneDDS
python3 -c "import cyclonedds; print('CycloneDDS installed successfully')"

# Or test ZeroMQ
python3 -c "import zmq; print('ZeroMQ installed successfully')"
```
