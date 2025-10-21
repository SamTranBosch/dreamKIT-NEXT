/**
 * @file Theme.qml
 * @brief Modern Material Design 3 inspired theme
 */

pragma Singleton
import QtQuick 2.15

QtObject {
    id: theme

    // Theme mode
    property bool darkMode: true

    // Primary colors
    property color primary: "#6750A4"        // Purple
    property color primaryVariant: "#4F378B"
    property color onPrimary: "#FFFFFF"

    // Secondary colors
    property color secondary: "#625B71"
    property color secondaryVariant: "#4A4458"
    property color onSecondary: "#FFFFFF"

    // Accent colors
    property color accent: "#7D5260"

    // Surface colors (dark mode)
    property color surface: darkMode ? "#1C1B1F" : "#FFFBFE"
    property color surfaceVariant: darkMode ? "#49454F" : "#E7E0EC"
    property color onSurface: darkMode ? "#E6E1E5" : "#1C1B1F"

    // Background colors
    property color backgroundTop: darkMode ? "#0D0C0F" : "#F5F5F5"
    property color backgroundBottom: darkMode ? "#1C1B1F" : "#E0E0E0"
    property color onBackground: darkMode ? "#E6E1E5" : "#1C1B1F"

    // Text colors
    property color textPrimary: darkMode ? "#E6E1E5" : "#1C1B1F"
    property color textSecondary: darkMode ? "#CAC4D0" : "#49454F"
    property color textTertiary: darkMode ? "#938F99" : "#79747E"

    // Semantic colors
    property color success: "#4CAF50"
    property color warning: "#FF9800"
    property color error: "#F44336"
    property color info: "#2196F3"

    // UI element colors
    property color divider: darkMode ? "#3B3B3B" : "#E0E0E0"
    property color overlay: darkMode ? "#000000" : "#FFFFFF"
    property real overlayOpacity: darkMode ? 0.7 : 0.6

    // Glassmorphism
    property color glassBackground: darkMode ? Qt.rgba(28, 27, 31, 0.7) : Qt.rgba(255, 251, 254, 0.7)
    property color glassBorder: darkMode ? Qt.rgba(230, 225, 229, 0.2) : Qt.rgba(28, 27, 31, 0.2)
    property real glassBlur: 20

    // Shadows
    property color shadowColor: Qt.rgba(0, 0, 0, darkMode ? 0.5 : 0.3)

    // Typography
    property int fontSizeDisplay: 64
    property int fontSizeHeadline: 40
    property int fontSizeTitle: 32
    property int fontSizeBody: 18
    property int fontSizeCaption: 14

    property string fontFamily: "Roboto"

    // Spacing
    property int spacing: 8
    property int spacingSmall: 4
    property int spacingLarge: 16
    property int spacingXLarge: 24

    // Border radius
    property int radiusSmall: 4
    property int radiusMedium: 8
    property int radiusLarge: 16
    property int radiusXLarge: 24
    property int radiusRound: 9999

    // Animation durations
    property int animationDuration: 250
    property int animationDurationFast: 150
    property int animationDurationSlow: 350

    // Easing curves
    property var easingStandard: Easing.InOutCubic
    property var easingDecelerate: Easing.OutCubic
    property var easingAccelerate: Easing.InCubic

    // Touch target sizes
    property int touchTargetMinSize: 60
    property int touchTargetRecommended: 72

    // Feature-specific
    property bool enableParticles: false
    property bool enableGlassmorphism: true
    property bool enableAnimations: true

    // Gauge colors (for dashboard)
    property color gaugeBackground: darkMode ? "#2C2C2C" : "#E0E0E0"
    property color gaugeNeedle: "#E53935"
    property color gaugeText: textPrimary

    // HVAC colors
    property color hvacCold: "#2196F3"
    property color hvacWarm: "#FF5722"
    property color hvacNeutral: "#9E9E9E"

    // Media player colors
    property color playerBackground: Qt.rgba(0, 0, 0, 0.8)
    property color playerControl: primary

    // Functions
    function withOpacity(color, opacity) {
        return Qt.rgba(color.r, color.g, color.b, opacity)
    }

    function darken(color, factor) {
        return Qt.darker(color, 1 + factor)
    }

    function lighten(color, factor) {
        return Qt.lighter(color, 1 + factor)
    }
}
