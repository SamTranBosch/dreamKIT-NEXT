/**
 * @file Dashboard.qml
 * @brief Main dashboard with feature tiles
 */

import QtQuick 2.15
import QtQuick.Layouts 1.15
import "../theme"
import "../components"

Item {
    id: root

    signal featureSelected(string featureId)

    // Welcome header
    GlassCard {
        id: welcomeCard
        anchors {
            top: parent.top
            left: parent.left
            right: parent.right
        }
        height: 120
        blur: 16

        RowLayout {
            anchors {
                fill: parent
                margins: Theme.spacingLarge
            }
            spacing: Theme.spacingLarge

            Column {
                Layout.fillWidth: true
                spacing: Theme.spacingSmall

                Text {
                    text: getGreeting()
                    font.pixelSize: Theme.fontSizeHeadline
                    font.weight: Font.Bold
                    color: Theme.textPrimary
                }

                Text {
                    text: "Welcome to your dreamKIT system"
                    font.pixelSize: Theme.fontSizeBody
                    color: Theme.textSecondary
                }
            }

            // Quick stats
            Row {
                spacing: Theme.spacingLarge

                Column {
                    spacing: 4

                    Text {
                        text: vehicleDataModel ? Math.round(vehicleDataModel.speed) : "0"
                        font.pixelSize: Theme.fontSizeHeadline
                        font.weight: Font.Bold
                        color: Theme.primary
                        anchors.horizontalCenter: parent.horizontalCenter
                    }

                    Text {
                        text: "km/h"
                        font.pixelSize: Theme.fontSizeCaption
                        color: Theme.textSecondary
                        anchors.horizontalCenter: parent.horizontalCenter
                    }
                }

                Rectangle {
                    width: 2
                    height: 60
                    color: Theme.divider
                }

                Column {
                    spacing: 4

                    Text {
                        text: vehicleDataModel ? Math.round(vehicleDataModel.rpm / 100) / 10 + "k" : "0"
                        font.pixelSize: Theme.fontSizeHeadline
                        font.weight: Font.Bold
                        color: Theme.accent
                        anchors.horizontalCenter: parent.horizontalCenter
                    }

                    Text {
                        text: "RPM"
                        font.pixelSize: Theme.fontSizeCaption
                        color: Theme.textSecondary
                        anchors.horizontalCenter: parent.horizontalCenter
                    }
                }
            }
        }
    }

    // Feature grid
    GridLayout {
        anchors {
            top: welcomeCard.bottom
            left: parent.left
            right: parent.right
            bottom: parent.bottom
            margins: Theme.spacingLarge
        }

        columns: 4
        rows: 2
        columnSpacing: Theme.spacingLarge
        rowSpacing: Theme.spacingLarge

        // Feature tiles
        FeatureTile {
            Layout.fillWidth: true
            Layout.fillHeight: true
            featureId: "3d_model"
            featureName: "3D Vehicle"
            icon: "qrc:/resources/icons/car-3d.svg"
            tileColor: "#E91E63"
            enabled: true
            onClicked: root.featureSelected(featureId)
        }

        FeatureTile {
            Layout.fillWidth: true
            Layout.fillHeight: true
            featureId: "hvac"
            featureName: "Climate"
            icon: "qrc:/resources/icons/ac.svg"
            tileColor: "#2196F3"
            enabled: true
            onClicked: root.featureSelected(featureId)
        }

        FeatureTile {
            Layout.fillWidth: true
            Layout.fillHeight: true
            featureId: "multimedia"
            featureName: "Media"
            icon: "qrc:/resources/icons/music.svg"
            tileColor: "#FF9800"
            enabled: true
            onClicked: root.featureSelected(featureId)
        }

        FeatureTile {
            Layout.fillWidth: true
            Layout.fillHeight: true
            featureId: "projection"
            featureName: "Phone Link"
            icon: "qrc:/resources/icons/phone-link.svg"
            tileColor: "#4CAF50"
            enabled: true
            onClicked: root.featureSelected(featureId)
        }

        FeatureTile {
            Layout.fillWidth: true
            Layout.fillHeight: true
            featureId: "camera"
            featureName: "Camera"
            icon: "qrc:/resources/icons/camera.svg"
            tileColor: "#9C27B0"
            enabled: true
            onClicked: root.featureSelected(featureId)
        }

        FeatureTile {
            Layout.fillWidth: true
            Layout.fillHeight: true
            featureId: "radio"
            featureName: "Radio"
            icon: "qrc:/resources/icons/radio.svg"
            tileColor: "#F44336"
            enabled: true
            onClicked: root.featureSelected(featureId)
        }

        FeatureTile {
            Layout.fillWidth: true
            Layout.fillHeight: true
            featureId: "bluetooth"
            featureName: "Bluetooth"
            icon: "qrc:/resources/icons/bluetooth.svg"
            tileColor: "#2196F3"
            enabled: true
            onClicked: root.featureSelected(featureId)
        }

        FeatureTile {
            Layout.fillWidth: true
            Layout.fillHeight: true
            featureId: "settings"
            featureName: "Settings"
            icon: "qrc:/resources/icons/settings.svg"
            tileColor: "#607D8B"
            enabled: true
            onClicked: root.featureSelected(featureId)
        }
    }

    // Helper functions
    function getGreeting() {
        var hour = new Date().getHours()
        if (hour < 12) return "Good Morning"
        if (hour < 18) return "Good Afternoon"
        return "Good Evening"
    }
}
