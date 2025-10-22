import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15

ApplicationWindow {
    id: root
    visible: true
    width: 1024
    height: 768
    title: "Camera Subscriber - DDS (QML)"

    color: "#2c3e50"

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 10
        spacing: 10

        // Header
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 60
            color: "#34495e"
            radius: 8

            RowLayout {
                anchors.fill: parent
                anchors.margins: 15
                spacing: 20

                Image {
                    source: "data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='%2395a5a6'%3E%3Cpath d='M12 2C6.48 2 2 6.48 2 12s4.48 10 10 10 10-4.48 10-10S17.52 2 12 2zm-2 15l-5-5 1.41-1.41L10 14.17l7.59-7.59L19 8l-9 9z'/%3E%3C/svg%3E"
                    Layout.preferredWidth: 30
                    Layout.preferredHeight: 30
                }

                Text {
                    text: "Camera Streaming - DDS"
                    font.pixelSize: 24
                    font.bold: true
                    color: "#ecf0f1"
                    Layout.fillWidth: true
                }

                Rectangle {
                    id: statusIndicator
                    width: 15
                    height: 15
                    radius: 7.5
                    color: videoBackend.isConnected ? "#27ae60" : "#e74c3c"

                    SequentialAnimation on opacity {
                        running: videoBackend.isConnected
                        loops: Animation.Infinite
                        NumberAnimation { to: 0.3; duration: 1000 }
                        NumberAnimation { to: 1.0; duration: 1000 }
                    }
                }

                Text {
                    text: videoBackend.isConnected ? "Connected" : "Waiting..."
                    font.pixelSize: 14
                    color: videoBackend.isConnected ? "#27ae60" : "#e74c3c"
                }
            }
        }

        // Video Display
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            color: "#34495e"
            radius: 8
            border.color: "#7f8c8d"
            border.width: 2

            Image {
                id: videoImage
                anchors.centerIn: parent
                width: parent.width - 20
                height: parent.height - 20
                fillMode: Image.PreserveAspectFit
                source: videoBackend.currentFrame
                smooth: true

                Text {
                    anchors.centerIn: parent
                    text: "Waiting for video stream..."
                    font.pixelSize: 20
                    color: "#95a5a6"
                    visible: videoImage.status !== Image.Ready
                }
            }
        }

        // Info Panel
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 100
            color: "#34495e"
            radius: 8

            GridLayout {
                anchors.fill: parent
                anchors.margins: 15
                columns: 4
                rowSpacing: 10
                columnSpacing: 20

                // Frame Count
                Column {
                    spacing: 5
                    Text {
                        text: "Frames"
                        font.pixelSize: 12
                        color: "#95a5a6"
                    }
                    Text {
                        text: videoBackend.frameCount
                        font.pixelSize: 20
                        font.bold: true
                        color: "#3498db"
                    }
                }

                // FPS
                Column {
                    spacing: 5
                    Text {
                        text: "FPS"
                        font.pixelSize: 12
                        color: "#95a5a6"
                    }
                    Text {
                        text: videoBackend.fps.toFixed(2)
                        font.pixelSize: 20
                        font.bold: true
                        color: "#e67e22"
                    }
                }

                // Resolution
                Column {
                    spacing: 5
                    Text {
                        text: "Resolution"
                        font.pixelSize: 12
                        color: "#95a5a6"
                    }
                    Text {
                        text: videoBackend.width + "x" + videoBackend.height
                        font.pixelSize: 20
                        font.bold: true
                        color: "#9b59b6"
                    }
                }

                // Timestamp
                Column {
                    spacing: 5
                    Layout.fillWidth: true
                    Text {
                        text: "Timestamp"
                        font.pixelSize: 12
                        color: "#95a5a6"
                    }
                    Text {
                        text: videoBackend.timestamp
                        font.pixelSize: 16
                        font.bold: true
                        color: "#1abc9c"
                        elide: Text.ElideRight
                        width: parent.width
                    }
                }
            }
        }
    }
}
