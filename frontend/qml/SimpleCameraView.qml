import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

ApplicationWindow {
    id: root
    visible: true
    width: 1280
    height: 720
    title: "dreamKIT Camera Test"
    color: "#000000"

    property bool isStreaming: false

    // Camera display
    Image {
        id: cameraImage
        anchors.fill: parent
        fillMode: Image.PreserveAspectFit
        cache: false
        asynchronous: false

        Text {
            anchors.centerIn: parent
            text: root.isStreaming ? "Streaming..." : "No Video Feed"
            font.pixelSize: 32
            font.bold: true
            color: "#ffffff"
            visible: !cameraImage.source || cameraImage.status !== Image.Ready
        }
    }

    // Overlay controls
    Rectangle {
        id: controlPanel
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: 120
        color: "#AA000000"

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 16
            spacing: 12

            // Camera selector
            RowLayout {
                Layout.fillWidth: true
                spacing: 12

                Text {
                    text: "Camera:"
                    color: "#ffffff"
                    font.pixelSize: 18
                }

                ComboBox {
                    id: cameraSelector
                    Layout.fillWidth: true
                    model: ListModel {
                        id: cameraListModel
                    }
                    textRole: "name"
                    enabled: !root.isStreaming

                    delegate: ItemDelegate {
                        width: cameraSelector.width
                        contentItem: Text {
                            text: model.name + " (" + model.id + ")"
                            color: "#000000"
                            font.pixelSize: 16
                            verticalAlignment: Text.AlignVCenter
                        }
                    }
                }

                Button {
                    text: "Refresh"
                    enabled: !root.isStreaming
                    onClicked: refreshCameraList()
                }
            }

            // Control buttons
            RowLayout {
                Layout.fillWidth: true
                spacing: 12

                Button {
                    id: startButton
                    text: "Start Stream"
                    Layout.fillWidth: true
                    enabled: !root.isStreaming && cameraSelector.currentIndex >= 0
                    onClicked: startStreaming()
                }

                Button {
                    id: stopButton
                    text: "Stop Stream"
                    Layout.fillWidth: true
                    enabled: root.isStreaming
                    onClicked: stopStreaming()
                }
            }
        }
    }

    // Status bar
    Rectangle {
        id: statusBar
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        height: 40
        color: "#AA000000"

        RowLayout {
            anchors.fill: parent
            anchors.margins: 8
            spacing: 12

            Rectangle {
                width: 12
                height: 12
                radius: 6
                color: root.isStreaming ? "#00ff00" : "#ff0000"
            }

            Text {
                id: statusText
                text: "Disconnected"
                color: "#ffffff"
                font.pixelSize: 16
                Layout.fillWidth: true
            }

            Text {
                id: fpsText
                text: "0 FPS"
                color: "#ffffff"
                font.pixelSize: 16
            }
        }
    }

    // Frame rate calculation
    property int frameCount: 0
    property real lastFpsUpdate: 0

    Timer {
        id: fpsTimer
        interval: 1000
        running: root.isStreaming
        repeat: true
        onTriggered: {
            var currentTime = Date.now() / 1000.0
            var elapsed = currentTime - root.lastFpsUpdate
            if (elapsed > 0) {
                var fps = root.frameCount / elapsed
                fpsText.text = Math.round(fps) + " FPS"
                root.frameCount = 0
                root.lastFpsUpdate = currentTime
            }
        }
    }

    // Functions
    function refreshCameraList() {
        console.log("Refreshing camera list...")
        if (cameraClient) {
            var cameras = cameraClient.getCameras()
            cameraListModel.clear()
            for (var i = 0; i < cameras.length; i++) {
                cameraListModel.append({
                    id: cameras[i].id,
                    name: cameras[i].name,
                    device_path: cameras[i].device_path
                })
            }
            statusText.text = "Found " + cameras.length + " camera(s)"
            console.log("Found", cameras.length, "cameras")
        }
    }

    function startStreaming() {
        if (cameraSelector.currentIndex < 0) {
            console.log("No camera selected")
            return
        }

        var camera = cameraListModel.get(cameraSelector.currentIndex)
        console.log("Starting stream for camera:", camera.id)

        statusText.text = "Configuring camera..."

        // Configure camera first
        if (cameraClient.configureCamera(camera.id, 1280, 720, 30, "MJPEG")) {
            statusText.text = "Starting stream..."

            // Start streaming
            if (cameraClient.startStreaming(camera.id, "medium")) {
                root.isStreaming = true
                statusText.text = "Streaming from " + camera.name
                root.frameCount = 0
                root.lastFpsUpdate = Date.now() / 1000.0
                console.log("Stream started successfully")
            } else {
                statusText.text = "Failed to start stream"
            }
        } else {
            statusText.text = "Failed to configure camera"
        }
    }

    function stopStreaming() {
        console.log("Stopping stream...")
        if (cameraClient) {
            cameraClient.stopStreaming()
            root.isStreaming = false
            statusText.text = "Stopped"
            cameraImage.source = ""
        }
    }

    function updateFrame() {
        // Update image source with timestamp to force refresh
        cameraImage.source = "image://camera/" + Date.now()
        root.frameCount++
    }

    // Initialize
    Component.onCompleted: {
        console.log("SimpleCameraView initialized")
        if (cameraClient) {
            // Connect to frameReceived signal
            cameraClient.frameReceived.connect(updateFrame)
            refreshCameraList()
        }
    }

    Component.onDestruction: {
        if (root.isStreaming) {
            stopStreaming()
        }
    }
}
