import QtQuick
import Quickshell
import Quickshell.Io

// UI state shared by the bar, desktop console and launcher, plus the IPC
// surface that Hyprland keybindings and the `ship` command use:
//
//   quickshell ipc call ship station nav
//   quickshell ipc call ship toggleWide
//   quickshell ipc call ship toggleLauncher
//   quickshell ipc call ship lock
Scope {
	id: root

	readonly property string designation: "GARRO-01"
	readonly property var stations: ["SYS", "NAV", "COMMS", "PWR", "SND"]

	property string station: "SYS"
	property bool wide: false
	property bool launcherOpen: false

	// Function-key map shared by the bar labels and the terminal key handler.
	readonly property var functionKeys: [
		{ key: Qt.Key_F4, label: "F4", name: "SYS" },
		{ key: Qt.Key_F5, label: "F5", name: "NAV" },
		{ key: Qt.Key_F6, label: "F6", name: "COMMS" },
		{ key: Qt.Key_F7, label: "F7", name: "PWR" },
		{ key: Qt.Key_F8, label: "F8", name: "SND" },
		{ key: Qt.Key_F9, label: "F9", name: "WIDE" },
		{ key: Qt.Key_F2, label: "F2", name: "LAUNCH" },
		{ key: Qt.Key_F3, label: "F3", name: "LOCK" }
	]

	function activate(name: string): void {
		if (stations.indexOf(name) !== -1) {
			station = name;
			wide = false;
		} else if (name === "WIDE") {
			wide = !wide;
		} else if (name === "LAUNCH") {
			launcherOpen = !launcherOpen;
		} else if (name === "LOCK") {
			Quickshell.execDetached(["hyprlock"]);
		}
	}

	// Returns true when the key belongs to the console, so callers can
	// consume it instead of passing it on (e.g. to the terminal).
	function handleKey(key: int): bool {
		const entry = functionKeys.find(item => item.key === key);
		if (!entry)
			return false;
		activate(entry.name);
		return true;
	}

	IpcHandler {
		target: "ship"

		function station(name: string): void {
			root.activate(name.toUpperCase());
		}

		function toggleWide(): void {
			root.activate("WIDE");
		}

		function toggleLauncher(): void {
			root.activate("LAUNCH");
		}

		function lock(): void {
			root.activate("LOCK");
		}
	}
}
