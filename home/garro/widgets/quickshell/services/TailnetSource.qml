import QtQuick
import Quickshell
import Quickshell.Io

// Tailscale peers from `tailscale status --json`. `running` is false when the
// daemon is stopped or the command is unavailable.
Scope {
	id: root

	property bool active: true

	property bool running: false
	// [{ name, address, online, self }]
	property var peers: []

	function parse(value: string): void {
		let status;
		try {
			status = JSON.parse(value);
		} catch (error) {
			running = false;
			peers = [];
			return;
		}

		running = status.BackendState === "Running";
		const describe = (node, self) => ({
			name: (node.HostName || node.DNSName || "?").toLowerCase(),
			address: (node.TailscaleIPs || ["--"])[0],
			online: self || node.Online === true,
			self: self
		});
		const others = Object.values(status.Peer || {}).map(node => describe(node, false));
		others.sort((a, b) => (b.online - a.online) || a.name.localeCompare(b.name));
		peers = (status.Self ? [describe(status.Self, true)] : []).concat(others);
	}

	Timer {
		interval: 30000
		running: root.active
		repeat: true
		triggeredOnStart: true
		onTriggered: if (!tailscaleProcess.running) tailscaleProcess.running = true
	}

	Process {
		id: tailscaleProcess

		command: ["tailscale", "status", "--json"]
		stdout: StdioCollector {
			onStreamFinished: root.parse(text)
		}
	}
}
