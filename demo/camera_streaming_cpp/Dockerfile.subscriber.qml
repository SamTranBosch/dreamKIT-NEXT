# Use the CycloneDDS base image
FROM cyclonedds-base:latest

# Copy source code - only need subscriber (QML) and IDL for this build
COPY idl/ /app/idl/
COPY subscriber/ /app/subscriber/
COPY CMakeLists.txt /app/

# Build only the QML subscriber
RUN mkdir -p build && cd build && \
    cmake -DBUILD_PUBLISHER=OFF -DBUILD_SUBSCRIBER=OFF -DBUILD_SUBSCRIBER_QML=ON .. && \
    make camera_subscriber_qml

# Set environment variables for DDS and QML
ENV CYCLONEDDS_URI=file:///app/cyclonedds.xml
ENV QT_QPA_PLATFORM=xcb
ENV QT_X11_GL_INTEGRATION=xcb

# Create DDS configuration
RUN echo '<?xml version="1.0" encoding="UTF-8" ?>\n\
<CycloneDDS xmlns="https://cdds.io/config" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xsi:schemaLocation="https://cdds.io/config https://raw.githubusercontent.com/eclipse-cyclonedds/cyclonedds/master/etc/cyclonedds.xsd">\n\
    <Domain id="any">\n\
        <General>\n\
            <NetworkInterfaceAddress>auto</NetworkInterfaceAddress>\n\
        </General>\n\
    </Domain>\n\
</CycloneDDS>' > /app/cyclonedds.xml

# Run the QML subscriber
CMD ["/app/build/camera_subscriber_qml"]
