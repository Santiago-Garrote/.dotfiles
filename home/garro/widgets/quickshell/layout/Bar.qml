import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland._Ipc
import QtQuick
import "../components"

// Top status line: designation, workspaces, function keys, telemetry, clock.
// One text line in the ASCII console style; the active item is shown in
// inverse video.
PanelWindow {
	id: root

	required property QtObject theme
	required property QtObject ship
	required property QtObject telemetry

	readonly property string separator: "  ||  "

	readonly property var workspaceIds: {
		const ids = Hyprland.workspaces.values.map(ws => ws.id).filter(id => id > 0);
		const highest = ids.reduce((max, id) => Math.max(max, id), 0);
		const result = [];
		for (let id = 1; id <= Math.max(5, highest); id++)
			result.push(id);
		return result;
	}

	function isOccupied(id: int): bool {
		const ws = Hyprland.workspaces.values.find(item => item.id === id);
		return ws !== undefined && ws.toplevels.values.length > 0;
	}

	function isKeyActive(name: string): bool {
		if (name === "WIDE")
			return ship.wide;
		if (name === "LAUNCH")
			return ship.launcherOpen;
		return name === ship.station && !ship.wide;
	}

	function rate(bytesPerSecond: real): string {
		return (bytesPerSecond / 1048576).toFixed(1) + "M";
	}

	anchors {
		top: true
		left: true
		right: true
	}
	implicitHeight: theme.sizes.barHeight
	color: theme.colors.background

	WlrLayershell.namespace: "quickshell-bar"
	WlrLayershell.layer: WlrLayer.Top

	SystemClock {
		id: clock

		precision: SystemClock.Seconds
	}

	Item {
		anchors.fill: parent
		anchors.leftMargin: root.theme.spacing.gapOuter
		anchors.rightMargin: root.theme.spacing.gapOuter

		layer.enabled: root.theme.effects.glowOpacity > 0
		layer.effect: GlowEffect {
			theme: root.theme
		}

		Row {
			anchors.verticalCenter: parent.verticalCenter

			InverseText {
				text: root.ship.designation
				active: true
			}

			Separator {}

			ConsoleText {
				theme: root.theme
				color: root.theme.colors.muted
				text: "WS "
			}

			Repeater {
				model: root.workspaceIds

				InverseText {
					required property int modelData

					readonly property bool focused: Hyprland.focusedWorkspace !== null && Hyprland.focusedWorkspace.id === modelData

					text: " " + modelData + " "
					active: focused
					textColor: focused ? root.theme.colors.background : (root.isOccupied(modelData) ? root.theme.colors.foreground : root.theme.colors.muted)
					onClicked: Hyprland.dispatch("hl.dsp.focus({ workspace = \"" + modelData + "\" })")
				}
			}

			Separator {}

			Repeater {
				model: root.ship.functionKeys

				Row {
					id: keyItem

					required property var modelData
					required property int index

					// Stations first, then the panel / launcher / lock group.
					Separator {
						visible: keyItem.modelData.name === "WIDE"
					}

					InverseText {
						text: " " + keyItem.modelData.label + " " + keyItem.modelData.name + " "
						active: root.isKeyActive(keyItem.modelData.name)
						onClicked: root.ship.activate(keyItem.modelData.name)
					}
				}
			}
		}

		Row {
			anchors {
				right: parent.right
				verticalCenter: parent.verticalCenter
			}

			ConsoleText {
				theme: root.theme
				color: root.theme.colors.muted
				text: "CPU " + String(root.telemetry.cpu.percent).padStart(2, "0") + "%  "
					+ "MEM " + String(root.telemetry.memory.percent).padStart(2, "0") + "%  "
					+ "NET " + root.rate(root.telemetry.network.rxRate) + "  "
					+ "PWR " + root.telemetry.power.percent + "%" + (root.telemetry.power.charging ? "+" : "")
			}

			Separator {}

			ConsoleText {
				theme: root.theme
				color: root.theme.colors.accent
				text: Qt.formatDateTime(clock.date, "hh:mm:ss")
			}
		}
	}

	Rectangle {
		anchors {
			left: parent.left
			right: parent.right
			bottom: parent.bottom
		}
		height: root.theme.borderWidth
		color: root.theme.colors.border
	}

	component Separator: ConsoleText {
		theme: root.theme
		color: root.theme.colors.muted
		text: root.separator
	}

	// Clickable label that switches to inverse video when active.
	component InverseText: Rectangle {
		id: cell

		property alias text: label.text
		property alias textColor: label.color
		property bool active: false

		signal clicked()

		implicitWidth: label.implicitWidth
		implicitHeight: label.implicitHeight
		color: active ? root.theme.colors.accent : "transparent"

		ConsoleText {
			id: label

			theme: root.theme
			color: cell.active ? root.theme.colors.background : root.theme.colors.foreground
		}

		MouseArea {
			anchors.fill: parent
			cursorShape: Qt.PointingHandCursor
			onClicked: cell.clicked()
		}
	}
}
