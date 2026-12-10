import Quickshell
import Quickshell.Hyprland._Ipc
import QtQuick
import "../components"
import "../widgets"

// Ship console shown on an empty workspace: station panel on the left, crew
// terminal filling the rest, one CRT treatment over both.
Scope {
	id: root

	required property QtObject theme
	required property QtObject ship
	required property QtObject telemetry

	readonly property var workspace: Hyprland.focusedWorkspace
	readonly property bool widgetsVisible: workspace !== null
		&& workspace.toplevels !== null
		&& workspace.toplevels.values.length === 0

	readonly property int panelGap: 16
	readonly property bool animate: root.theme.motion.enabled

	WidgetWindow {
		theme: root.theme
		shown: root.widgetsVisible
		placement: "fill"
		margin: root.theme.spacing.gapOuter
		// The bar reserves this strip as an exclusive zone, but WidgetWindow
		// ignores exclusive zones (ExclusionMode.Ignore), so clear it here.
		insetTop: root.theme.sizes.barHeight
		keyboardFocusable: true

		Item {
			id: consoleScreen

			anchors.fill: parent
			transform: Scale {
				id: powerScale

				origin.y: consoleScreen.height / 2
			}

			StationPanel {
				id: panel

				anchors {
					top: parent.top
					bottom: parent.bottom
					left: parent.left
				}
				width: root.ship.wide ? 0 : implicitWidth
				visible: width > 0
				theme: root.theme
				ship: root.ship
				telemetry: root.telemetry
				running: root.widgetsVisible

				Behavior on width {
					NumberAnimation {
						duration: root.animate ? 200 : 0
						easing.type: Easing.OutCubic
					}
				}
			}

			TerminalWidget {
				anchors {
					top: parent.top
					bottom: parent.bottom
					left: panel.right
					leftMargin: panel.visible ? root.panelGap : 0
					right: parent.right
				}
				theme: root.theme
				status: root.ship.wide ? "WIDE -- F9 RESTORE PANEL" : "STATION " + root.ship.station
				keyFilter: key => root.ship.handleKey(key)
			}
		}

		CrtOverlay {
			anchors.fill: parent
			theme: root.theme
		}
	}

	// CRT power-on: the picture opens from a horizontal line whenever the
	// console appears.
	onWidgetsVisibleChanged: {
		if (widgetsVisible && animate)
			powerOn.restart();
	}

	NumberAnimation {
		id: powerOn

		target: powerScale
		property: "yScale"
		from: 0.005
		to: 1
		duration: 260
		easing.type: Easing.OutCubic
	}

	// Occasional brief brightness dip. Only runs while the console is visible,
	// and only every few seconds, so the surface is not redrawn continuously.
	Timer {
		interval: 6000
		running: root.widgetsVisible && root.animate && root.theme.effects.flicker
		repeat: true
		onTriggered: {
			interval = 4000 + Math.random() * 6000;
			flicker.restart();
		}
	}

	SequentialAnimation {
		id: flicker

		NumberAnimation { target: consoleScreen; property: "opacity"; to: 0.82; duration: 40 }
		NumberAnimation { target: consoleScreen; property: "opacity"; to: 1; duration: 60 }
		NumberAnimation { target: consoleScreen; property: "opacity"; to: 0.9; duration: 40 }
		NumberAnimation { target: consoleScreen; property: "opacity"; to: 1; duration: 90 }
	}
}
