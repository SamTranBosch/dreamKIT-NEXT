/**
 * @file FeatureTile.qml
 * @brief Animated feature tile for dashboard
 */

import QtQuick 2.15
import QtQuick.Controls 2.15
import QtGraphicalEffects 1.15
import "../theme"

Item {
    id: root

    // Properties
    property string featureId: ""
    property string featureName: "Feature"
    property string icon: ""
    property bool enabled: true
    property color tileColor: Theme.primary

    signal clicked()

    width: 200
    height: 200

    // State for animations
    state: "normal"

    states: [
        State {
            name: "normal"
            PropertyChanges { target: glassCard; scale: 1.0; opacity: enabled ? 1.0 : 0.5 }
        },
        State {
            name: "hovered"
            when: mouseArea.containsMouse && enabled
            PropertyChanges { target: glassCard; scale: 1.05 }
            PropertyChanges { target: glowEffect; opacity: 0.6 }
        },
        State {
            name: "pressed"
            when: mouseArea.pressed && enabled
            PropertyChanges { target: glassCard; scale: 0.95 }
        }
    ]

    transitions: [
        Transition {
            NumberAnimation {
                properties: "scale,opacity"
                duration: Theme.animationDurationFast
                easing.type: Theme.easingStandard
            }
        }
    ]

    // Glow effect (appears on hover)
    Rectangle {
        id: glowEffect
        anchors.centerIn: glassCard
        width: glassCard.width + 20
        height: glassCard.height + 20
        radius: Theme.radiusLarge + 10
        color: tileColor
        opacity: 0

        layer.enabled: true
        layer.effect: FastBlur {
            radius: 32
            transparentBorder: true
        }

        Behavior on opacity {
            NumberAnimation { duration: Theme.animationDuration }
        }
    }

    // Main card
    GlassCard {
        id: glassCard
        anchors.fill: parent
        blur: 16
        borderRadius: Theme.radiusLarge

        Column {
            anchors.centerIn: parent
            spacing: Theme.spacing * 2

            // Icon
            Rectangle {
                width: 80
                height: 80
                radius: Theme.radiusXLarge
                color: Qt.rgba(tileColor.r, tileColor.g, tileColor.b, 0.2)
                anchors.horizontalCenter: parent.horizontalCenter

                Image {
                    anchors.centerIn: parent
                    source: icon
                    width: 48
                    height: 48
                    sourceSize: Qt.size(48, 48)
                    smooth: true

                    ColorOverlay {
                        anchors.fill: parent
                        source: parent
                        color: enabled ? tileColor : Theme.textTertiary
                    }
                }
            }

            // Feature name
            Text {
                text: featureName
                font.pixelSize: Theme.fontSizeBody
                font.weight: Font.Medium
                color: enabled ? Theme.textPrimary : Theme.textTertiary
                anchors.horizontalCenter: parent.horizontalCenter
            }
        }

        // Disabled overlay
        Rectangle {
            anchors.fill: parent
            radius: Theme.radiusLarge
            color: Theme.overlay
            opacity: enabled ? 0 : 0.3
            visible: !enabled
        }
    }

    // Mouse interaction
    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: enabled ? Qt.PointingHandCursor : Qt.ForbiddenCursor
        enabled: root.enabled

        onClicked: {
            if (root.enabled) {
                hapticFeedback()
                root.clicked()
            }
        }
    }

    // Haptic feedback function (placeholder)
    function hapticFeedback() {
        // In production, trigger actual haptic feedback via Qt API
        console.log("Haptic feedback triggered for:", featureName)
    }
}
