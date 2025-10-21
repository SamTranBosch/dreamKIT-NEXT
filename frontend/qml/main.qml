/**
 * @file main.qml
 * @brief Main QML entry point with modern UI
 */

import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Controls.Material 2.15
import QtQuick.Layouts 1.15
import QtGraphicalEffects 1.15
import "theme"
import "screens"
import "components"

ApplicationWindow {
    id: root
    visible: true
    width: 1920
    height: 1080
    title: "dreamKIT IVI System"

    // Material Design theme
    Material.theme: Theme.darkMode ? Material.Dark : Material.Light
    Material.primary: Theme.primary
    Material.accent: Theme.accent

    // Properties
    property int currentScreen: 0
    property bool isDriving: vehicleDataModel ? vehicleDataModel.speed > 5.0 : false

    // Background with gradient
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: Theme.backgroundTop }
            GradientStop { position: 1.0; color: Theme.backgroundBottom }
        }
    }

    // Animated background particles (optional, for visual flair)
    ParticleSystem {
        id: particleSystem
        anchors.fill: parent
        running: Theme.enableParticles

        ImageParticle {
            source: "qrc:/resources/images/particle.png"
            color: Theme.primary
            alpha: 0.1
            colorVariation: 0.2
        }

        Emitter {
            anchors.fill: parent
            emitRate: 2
            lifeSpan: 10000
            size: 32
            sizeVariation: 16

            velocity: AngleDirection {
                angle: 270
                angleVariation: 30
                magnitude: 20
                magnitudeVariation: 10
            }
        }
    }

    // Main content area
    StackLayout {
        id: mainStack
        anchors {
            top: statusBar.bottom
            left: parent.left
            right: parent.right
            bottom: bottomBar.top
            margins: Theme.spacing
        }

        currentIndex: currentScreen

        // Screen 0: Dashboard
        Dashboard {
            id: dashboard
            onFeatureSelected: function(featureId) {
                switchToFeature(featureId)
            }
        }

        // Screen 1: 3D Vehicle View
        VehicleView3D {
            id: vehicleView
        }

        // Screen 2: HVAC Control
        HVACScreen {
            id: hvacScreen
        }

        // Screen 3: Multimedia Center
        MultimediaScreen {
            id: multimediaScreen
        }

        // Screen 4: Camera View
        CameraView {
            id: cameraView
        }

        // Screen 5: Projection (CarPlay/Android Auto)
        ProjectionScreen {
            id: projectionScreen
        }

        // Screen 6: Settings
        SettingsScreen {
            id: settingsScreen
        }
    }

    // Top status bar
    GlassCard {
        id: statusBar
        anchors {
            top: parent.top
            left: parent.left
            right: parent.right
            margins: Theme.spacing
        }
        height: 60
        blur: 20

        RowLayout {
            anchors {
                fill: parent
                margins: Theme.spacing
            }
            spacing: Theme.spacing * 2

            // Vehicle status
            Row {
                spacing: Theme.spacing

                Image {
                    source: "qrc:/resources/icons/car.svg"
                    width: 32
                    height: 32
                    sourceSize: Qt.size(32, 32)
                    ColorOverlay {
                        anchors.fill: parent
                        source: parent
                        color: Theme.textPrimary
                    }
                }

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: vehicleDataModel ? Math.round(vehicleDataModel.speed) + " km/h" : "-- km/h"
                    font.pixelSize: Theme.fontSizeBody
                    font.weight: Font.Bold
                    color: Theme.textPrimary
                }
            }

            // Temperature
            Row {
                spacing: Theme.spacing

                Image {
                    source: "qrc:/resources/icons/temperature.svg"
                    width: 24
                    height: 24
                    sourceSize: Qt.size(24, 24)
                    ColorOverlay {
                        anchors.fill: parent
                        source: parent
                        color: Theme.textPrimary
                    }
                }

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: hvacController ? Math.round(hvacController.currentTemp) + "°C" : "22°C"
                    font.pixelSize: Theme.fontSizeBody
                    color: Theme.textPrimary
                }
            }

            Item { Layout.fillWidth: true } // Spacer

            // Connection indicators
            Row {
                spacing: Theme.spacing * 2

                // Projection status
                Rectangle {
                    width: 80
                    height: 32
                    radius: 16
                    color: projectionController && projectionController.isActive ?
                           Theme.success : Theme.surfaceVariant
                    visible: projectionController && projectionController.isActive

                    Row {
                        anchors.centerIn: parent
                        spacing: 4

                        Image {
                            source: projectionController ? projectionController.projectionIcon : ""
                            width: 20
                            height: 20
                        }

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: projectionController ? projectionController.deviceName : ""
                            font.pixelSize: Theme.fontSizeCaption
                            color: Theme.textPrimary
                        }
                    }
                }

                // Time
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: Qt.formatTime(new Date(), "hh:mm")
                    font.pixelSize: Theme.fontSizeHeadline
                    font.weight: Font.Bold
                    color: Theme.textPrimary
                }
            }
        }
    }

    // Bottom navigation bar
    GlassCard {
        id: bottomBar
        anchors {
            bottom: parent.bottom
            left: parent.left
            right: parent.right
            margins: Theme.spacing
        }
        height: 80
        blur: 20

        Row {
            anchors.centerIn: parent
            spacing: Theme.spacing * 2

            // Quick info tiles
            Row {
                spacing: Theme.spacing

                Text {
                    text: "Speed: " + (vehicleDataModel ? Math.round(vehicleDataModel.speed) : 0)
                    font.pixelSize: Theme.fontSizeBody
                    color: Theme.textSecondary
                }

                Text {
                    text: "│"
                    font.pixelSize: Theme.fontSizeBody
                    color: Theme.divider
                }

                Text {
                    text: "RPM: " + (vehicleDataModel ? Math.round(vehicleDataModel.rpm) : 0)
                    font.pixelSize: Theme.fontSizeBody
                    color: Theme.textSecondary
                }

                Text {
                    text: "│"
                    font.pixelSize: Theme.fontSizeBody
                    color: Theme.divider
                }

                Text {
                    text: "Fuel: " + (vehicleDataModel ? Math.round(vehicleDataModel.fuelLevel) : 0) + "%"
                    font.pixelSize: Theme.fontSizeBody
                    color: Theme.textSecondary
                }
            }
        }
    }

    // Safety interlock overlay (when driving fast)
    Rectangle {
        id: safetyOverlay
        anchors.fill: parent
        color: Qt.rgba(0, 0, 0, 0.9)
        visible: isDriving && (currentScreen === 3 || currentScreen === 5) // Multimedia or Projection
        z: 100

        Column {
            anchors.centerIn: parent
            spacing: Theme.spacing * 2

            Image {
                source: "qrc:/resources/icons/warning.svg"
                width: 128
                height: 128
                anchors.horizontalCenter: parent.horizontalCenter
                ColorOverlay {
                    anchors.fill: parent
                    source: parent
                    color: Theme.warning
                }
            }

            Text {
                text: "Video Disabled While Driving"
                font.pixelSize: Theme.fontSizeHeadline
                font.weight: Font.Bold
                color: Theme.textPrimary
                anchors.horizontalCenter: parent.horizontalCenter
            }

            Text {
                text: "Audio continues to play.\nVideo will resume when vehicle stops."
                font.pixelSize: Theme.fontSizeBody
                color: Theme.textSecondary
                horizontalAlignment: Text.AlignHCenter
                anchors.horizontalCenter: parent.horizontalCenter
            }
        }
    }

    // Automatic reverse camera trigger
    Connections {
        target: vehicleDataModel
        function onGearChanged() {
            if (vehicleDataModel && vehicleDataModel.gear === "R") {
                currentScreen = 4 // Switch to camera view
            }
        }
    }

    // Functions
    function switchToFeature(featureId) {
        switch(featureId) {
            case "dashboard":
                currentScreen = 0
                break
            case "3d_model":
                currentScreen = 1
                break
            case "hvac":
                currentScreen = 2
                break
            case "multimedia":
                currentScreen = 3
                break
            case "camera":
                currentScreen = 4
                break
            case "projection":
                currentScreen = 5
                break
            case "settings":
                currentScreen = 6
                break
            default:
                currentScreen = 0
        }
    }

    // Smooth transitions between screens
    StackLayout.onCurrentIndexChanged: {
        transitionAnimation.restart()
    }

    NumberAnimation {
        id: transitionAnimation
        target: mainStack
        property: "opacity"
        from: 0.0
        to: 1.0
        duration: Theme.animationDuration
        easing.type: Easing.OutCubic
    }
}
