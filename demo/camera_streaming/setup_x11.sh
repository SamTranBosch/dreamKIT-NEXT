#!/bin/bash
# Setup X11 authentication for Docker containers

echo "Setting up X11 authentication for Docker containers..."

# Allow X11 connections from localhost
xhost +local:docker > /dev/null 2>&1

# Create X11 auth file for Docker
touch /tmp/.docker.xauth
xauth nlist $DISPLAY | sed -e 's/^..../ffff/' | xauth -f /tmp/.docker.xauth nmerge -

# Make sure it's readable
chmod 644 /tmp/.docker.xauth

echo "X11 setup complete!"
echo "DISPLAY=$DISPLAY"
echo "XAUTHORITY=/tmp/.docker.xauth"
