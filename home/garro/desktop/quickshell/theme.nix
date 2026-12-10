{ pkgs, theme }:

pkgs.writeText "Theme.qml" ''
  import QtQuick

  QtObject {
    readonly property QtObject colors: QtObject {
      readonly property color background: "#${theme.colors.background}"
      readonly property color surface: "#${theme.colors.surface}"
      readonly property color border: "#${theme.colors.border}"
      readonly property color foreground: "#${theme.colors.foreground}"
      readonly property color muted: "#${theme.colors.muted}"
      readonly property color accent: "#${theme.colors.accent}"
      readonly property color error: "#${theme.colors.error}"
    }

    readonly property QtObject spacing: QtObject {
      readonly property int small: ${toString theme.geometry.spacingSmall}
      readonly property int medium: ${toString theme.geometry.spacingMedium}
      readonly property int gapInner: ${toString theme.geometry.gapInner}
      readonly property int gapOuter: ${toString theme.geometry.gapOuter}
    }

    readonly property int cornerRadius: ${toString theme.geometry.radius}
    readonly property int borderWidth: ${toString theme.geometry.borderWidth}

    readonly property QtObject fonts: QtObject {
      readonly property string ui: "${theme.typography.interface}"
      readonly property string monospace: "${theme.typography.monospace}"
      readonly property string display: "${theme.typography.display}"
    }

    readonly property QtObject fontSizes: QtObject {
      readonly property int small: ${toString theme.typography.sizes.small}
      readonly property int medium: ${toString theme.typography.sizes.medium}
      readonly property int large: ${toString theme.typography.sizes.large}
      readonly property int clockDigit: ${toString theme.typography.sizes.clockDigit}
    }

    readonly property QtObject sizes: QtObject {
      readonly property int barHeight: 30
    }

    readonly property QtObject opacity: QtObject {
      readonly property real widgetVisible: ${toString theme.opacity.widgetVisible}
      readonly property real widgetHidden: ${toString theme.opacity.widgetHidden}
    }

    readonly property QtObject motion: QtObject {
      readonly property bool enabled: ${if theme.motion.enabled then "true" else "false"}
      readonly property int widgetFadeMs: ${toString theme.motion.widgetFadeMs}
    }

    readonly property QtObject effects: QtObject {
      readonly property real scanlineOpacity: ${toString theme.effects.scanlineOpacity}
      readonly property int scanlineSpacing: ${toString theme.effects.scanlineSpacing}
      readonly property real vignetteOpacity: ${toString theme.effects.vignetteOpacity}
      readonly property real glowBlur: ${toString theme.effects.glowBlur}
      readonly property real glowOpacity: ${toString theme.effects.glowOpacity}
      readonly property bool flicker: ${if theme.effects.flicker then "true" else "false"}
    }
  }
''
