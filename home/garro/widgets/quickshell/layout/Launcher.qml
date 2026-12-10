import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Shapes
import "../components"

// Program select ring. Two levels: groups (derived from .desktop categories),
// then the programs inside the chosen group. Typing skips the groups and
// searches every program.
//
// Keys: Left/Right (or Up/Down) rotate, Enter opens/launches,
// Esc/Backspace go back, Esc on the group ring closes.
PanelWindow {
	id: root

	required property QtObject theme
	required property QtObject ship

	readonly property var groupOrder: ["SYSTEMS", "COMMS", "MEDIA", "DEV", "SIM", "OFFICE", "MISC"]
	readonly property int maxSlots: 12
	readonly property real ringRadius: Math.min(230, height * 0.32)
	readonly property real centerX: width / 2
	readonly property real centerY: height / 2

	property string group: ""
	property int selected: 0
	property int groupSelected: 0

	readonly property var applications: DesktopEntries.applications.values
		.filter(entry => !entry.noDisplay)
		.sort((a, b) => a.name.localeCompare(b.name))

	readonly property var items: buildItems(group, query.text, applications)
	readonly property int current: items.length > 0 ? ((selected % items.length) + items.length) % items.length : 0
	readonly property var currentItem: items.length > 0 ? items[current] : null

	function groupOf(entry: var): string {
		const categories = entry.categories || [];
		const has = names => names.some(name => categories.indexOf(name) !== -1);
		if (has(["Game"]))
			return "SIM";
		if (has(["Development", "IDE"]))
			return "DEV";
		if (has(["Network", "WebBrowser", "Email", "Chat", "InstantMessaging"]))
			return "COMMS";
		if (has(["AudioVideo", "Audio", "Video", "Graphics", "Player", "Recorder"]))
			return "MEDIA";
		if (has(["Office", "Education", "Science"]))
			return "OFFICE";
		if (has(["System", "TerminalEmulator", "Settings", "Monitor", "FileManager", "Utility", "FileTools"]))
			return "SYSTEMS";
		return "MISC";
	}

	function describe(entry: var): string {
		return (entry.genericName || entry.comment || "").toUpperCase();
	}

	function buildItems(groupName: string, text: string, apps: var): var {
		const search = text.trim().toLowerCase();
		if (search.length > 0) {
			return apps
				.filter(entry => (entry.name + " " + entry.genericName + " " + (entry.keywords || []).join(" ")).toLowerCase().indexOf(search) !== -1)
				.slice(0, 24)
				.map(entry => ({ name: entry.name, detail: groupOf(entry) + " / " + describe(entry), entry: entry }));
		}

		if (groupName === "") {
			const members = {};
			for (const entry of apps) {
				const key = groupOf(entry);
				members[key] = (members[key] || []).concat([entry.name.toUpperCase()]);
			}
			return groupOrder
				.filter(key => members[key] !== undefined)
				.map(key => ({ name: key, detail: members[key].length + " MODULES", preview: members[key].join(" / "), entry: null }));
		}

		return apps
			.filter(entry => groupOf(entry) === groupName)
			.map(entry => ({ name: entry.name, detail: describe(entry), entry: entry }));
	}

	// Ring position of item `index` relative to the selection, or null when
	// it falls outside the visible slots of a crowded ring.
	function slotOf(index: int): var {
		const count = items.length;
		let offset = ((index - current) % count + count) % count;
		if (count <= maxSlots)
			return offset;
		if (offset >= count / 2)
			offset -= count;
		return offset >= -maxSlots / 2 && offset < maxSlots / 2 ? offset : null;
	}

	function angleOf(slot: real): real {
		return slot / Math.min(items.length, maxSlots) * Math.PI * 2 - Math.PI / 2;
	}

	function launch(entry: var): void {
		const command = Array.prototype.slice.call(entry.command);
		if (command.length === 0)
			return;
		const argv = entry.runInTerminal ? ["kitty", "-e"].concat(command) : command;
		Quickshell.execDetached(["uwsm", "app", "--"].concat(argv));
		close();
	}

	function activate(): void {
		const item = currentItem;
		if (item === null)
			return;
		if (item.entry === null) {
			groupSelected = current;
			group = item.name;
			selected = 0;
		} else {
			launch(item.entry);
		}
	}

	function back(): void {
		group = "";
		selected = groupSelected;
	}

	function close(): void {
		ship.launcherOpen = false;
	}

	visible: ship.launcherOpen
	anchors {
		top: true
		bottom: true
		left: true
		right: true
	}
	exclusionMode: ExclusionMode.Ignore
	// Opaque on purpose: the launcher replaces the screen like a console
	// page instead of floating over the windows behind it.
	color: theme.colors.background

	WlrLayershell.namespace: "quickshell-launcher"
	WlrLayershell.layer: WlrLayer.Overlay
	WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

	onVisibleChanged: {
		if (!visible)
			return;
		group = "";
		selected = 0;
		query.text = "";
		query.forceActiveFocus();
	}

	// Clicking empty space closes the launcher.
	MouseArea {
		anchors.fill: parent
		onClicked: root.close()
	}

	Item {
		anchors.fill: parent

		layer.enabled: root.theme.effects.glowOpacity > 0
		layer.effect: GlowEffect {
			theme: root.theme
		}

		Shape {
			anchors.fill: parent

			ShapePath {
				strokeColor: root.theme.colors.border
				strokeWidth: root.theme.borderWidth
				strokeStyle: ShapePath.DashLine
				dashPattern: [2, 5]
				fillColor: "transparent"

				PathAngleArc {
					centerX: root.centerX
					centerY: root.centerY
					radiusX: root.ringRadius
					radiusY: root.ringRadius
					startAngle: 0
					sweepAngle: 360
				}
			}

			ShapePath {
				strokeColor: root.theme.colors.accent
				strokeWidth: root.theme.borderWidth
				fillColor: "transparent"

				PathAngleArc {
					centerX: root.centerX
					centerY: root.centerY
					radiusX: 120
					radiusY: 120
					startAngle: 0
					sweepAngle: 360
				}
			}
		}

		Repeater {
			model: root.items

			Rectangle {
				id: slotItem

				required property var modelData
				required property int index

				readonly property var slot: root.slotOf(index)
				readonly property bool isSelected: index === root.current
				readonly property real angle: root.angleOf(slot === null ? 0 : slot)

				visible: slot !== null
				width: 150
				height: itemLabel.implicitHeight + itemDetail.implicitHeight + 6
				x: root.centerX + Math.cos(angle) * root.ringRadius - width / 2
				y: root.centerY + Math.sin(angle) * root.ringRadius - height / 2
				color: isSelected ? root.theme.colors.accent : "transparent"

				Behavior on x {
					NumberAnimation {
						duration: root.theme.motion.enabled ? 220 : 0
						easing.type: Easing.OutCubic
					}
				}
				Behavior on y {
					NumberAnimation {
						duration: root.theme.motion.enabled ? 220 : 0
						easing.type: Easing.OutCubic
					}
				}

				ConsoleText {
					id: itemLabel

					anchors.horizontalCenter: parent.horizontalCenter
					y: 3
					width: parent.width - 8
					horizontalAlignment: Text.AlignHCenter
					elide: Text.ElideRight
					theme: root.theme
					color: slotItem.isSelected ? root.theme.colors.background : root.theme.colors.foreground
					text: "[ " + slotItem.modelData.name.toUpperCase() + " ]"
				}

				ConsoleText {
					id: itemDetail

					anchors.top: itemLabel.bottom
					anchors.horizontalCenter: parent.horizontalCenter
					width: parent.width - 8
					horizontalAlignment: Text.AlignHCenter
					elide: Text.ElideRight
					theme: root.theme
					size: root.theme.fontSizes.small
					color: slotItem.isSelected ? root.theme.colors.background : root.theme.colors.muted
					text: slotItem.modelData.detail
				}

				MouseArea {
					anchors.fill: parent
					cursorShape: Qt.PointingHandCursor
					onClicked: {
						if (slotItem.isSelected) {
							root.activate();
						} else {
							root.selected = slotItem.index;
						}
						query.forceActiveFocus();
					}
				}
			}
		}

		Column {
			x: root.centerX - width / 2
			y: root.centerY - height / 2
			width: 210
			spacing: root.theme.spacing.small

			ConsoleText {
				width: parent.width
				horizontalAlignment: Text.AlignHCenter
				theme: root.theme
				color: root.theme.colors.accent
				text: query.text.length > 0 ? "SEARCH ALL" : (root.group === "" ? "SELECT GROUP" : "SELECT > " + root.group)
			}

			ConsoleText {
				width: parent.width
				horizontalAlignment: Text.AlignHCenter
				elide: Text.ElideRight
				theme: root.theme
				size: root.theme.fontSizes.large + 4
				text: root.currentItem !== null ? root.currentItem.name.toUpperCase() : "NO MATCH"
			}

			ConsoleText {
				width: parent.width
				horizontalAlignment: Text.AlignHCenter
				wrapMode: Text.WordWrap
				maximumLineCount: 3
				elide: Text.ElideRight
				theme: root.theme
				size: root.theme.fontSizes.small
				color: root.theme.colors.muted
				text: root.currentItem === null ? "" : (root.currentItem.preview || root.currentItem.detail)
			}

			Row {
				anchors.horizontalCenter: parent.horizontalCenter
				spacing: root.theme.spacing.small

				ConsoleText {
					theme: root.theme
					color: root.theme.colors.accent
					text: "LOAD>"
				}

				TextInput {
					id: query

					width: 110
					color: root.theme.colors.foreground
					selectionColor: root.theme.colors.accent
					selectedTextColor: root.theme.colors.background
					font.family: root.theme.fonts.monospace
					font.pixelSize: root.theme.fontSizes.medium
					cursorVisible: true
					focus: true

					onTextChanged: root.selected = 0

					Keys.onPressed: event => {
						switch (event.key) {
						case Qt.Key_Right:
						case Qt.Key_Down:
						case Qt.Key_Tab:
							root.selected = root.current + 1;
							break;
						case Qt.Key_Left:
						case Qt.Key_Up:
						case Qt.Key_Backtab:
							root.selected = root.current - 1;
							break;
						case Qt.Key_Return:
						case Qt.Key_Enter:
							root.activate();
							break;
						case Qt.Key_Escape:
							if (query.text.length > 0)
								query.text = "";
							else if (root.group !== "")
								root.back();
							else
								root.close();
							break;
						case Qt.Key_Backspace:
							if (query.text.length > 0 || root.group === "")
								return;
							root.back();
							break;
						default:
							return;
						}
						event.accepted = true;
					}
				}
			}
		}

		ConsoleText {
			anchors.horizontalCenter: parent.horizontalCenter
			anchors.bottom: parent.bottom
			anchors.bottomMargin: 40
			theme: root.theme
			color: root.theme.colors.muted
			text: query.text.length > 0 ? "<> ROTATE -- ENTER LOAD -- ESC CLEAR"
				: (root.group !== "" ? "<> ROTATE -- ENTER LOAD -- ESC/BKSP BACK TO GROUPS"
				: "<> ROTATE -- ENTER OPEN GROUP -- TYPE TO SEARCH ALL -- ESC ABORT")
		}
	}

	CrtOverlay {
		anchors.fill: parent
		theme: root.theme
	}
}
