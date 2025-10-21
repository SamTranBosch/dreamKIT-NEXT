/**
 * @file GlassCard.qml
 * @brief Glassmorphism card component with blur effect
 */

import QtQuick 2.15
import QtGraphicalEffects 1.15
import "../theme"

Item {
    id: root

    // Properties
    property int blur: 20
    property int borderRadius: Theme.radiusLarge
    property color backgroundColor: Theme.glassBackground
    property color borderColor: Theme.glassBorder
    property int borderWidth: 1
    property real backgroundOpacity: 0.7

    // Shadow properties
    property bool enableShadow: true
    property int shadowRadius: 16
    property color shadowColor: Theme.shadowColor

    // Default size
    width: 200
    height: 100

    // Shadow layer
    Rectangle {
        id: shadow
        anchors.fill: parent
        anchors.margins: -shadowRadius
        radius: borderRadius
        color: "transparent"
        visible: enableShadow

        layer.enabled: true
        layer.effect: DropShadow {
            transparentBorder: true
            horizontalOffset: 0
            verticalOffset: 4
            radius: shadowRadius
            samples: shadowRadius * 2 + 1
            color: shadowColor
        }
    }

    // Background with blur
    Rectangle {
        id: background
        anchors.fill: parent
        radius: borderRadius
        color: backgroundColor
        opacity: backgroundOpacity

        // Blur effect (if enabled)
        layer.enabled: Theme.enableGlassmorphism && blur > 0
        layer.effect: FastBlur {
            radius: blur
            transparentBorder: true
        }

        // Border
        border.width: borderWidth
        border.color: borderColor
    }

    // Content goes here (via children)
    // Children will be rendered on top of the glass background
}
