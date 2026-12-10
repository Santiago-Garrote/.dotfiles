import QtQuick
import QtQuick.Shapes

// Static CRT treatment drawn above a surface: horizontal scanlines plus a
// radial vignette. Purely decorative and click-through.
Item {
	id: root

	required property QtObject theme

	property bool vignette: true

	Repeater {
		model: root.theme.effects.scanlineOpacity > 0 ? Math.ceil(root.height / root.theme.effects.scanlineSpacing) : 0

		Rectangle {
			required property int index

			y: index * root.theme.effects.scanlineSpacing
			width: root.width
			height: 1
			color: root.theme.colors.background
			opacity: root.theme.effects.scanlineOpacity
		}
	}

	Shape {
		anchors.fill: parent
		visible: root.vignette && root.theme.effects.vignetteOpacity > 0
		opacity: root.theme.effects.vignetteOpacity

		ShapePath {
			strokeWidth: 0
			strokeColor: "transparent"
			fillGradient: RadialGradient {
				centerX: root.width / 2
				centerY: root.height / 2
				focalX: centerX
				focalY: centerY
				centerRadius: Math.max(root.width, root.height) * 0.72

				GradientStop {
					position: 0.6
					color: "transparent"
				}
				GradientStop {
					position: 1
					color: root.theme.colors.background
				}
			}

			startX: 0
			startY: 0
			PathLine { x: root.width; y: 0 }
			PathLine { x: root.width; y: root.height }
			PathLine { x: 0; y: root.height }
			PathLine { x: 0; y: 0 }
		}
	}
}
