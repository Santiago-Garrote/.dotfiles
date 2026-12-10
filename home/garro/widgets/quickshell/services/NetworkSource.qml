import QtQuick
import Quickshell
import Quickshell.Io

// Active network link (via nmcli) and its traffic rates (via /proc/net/dev).
Scope {
	id: root

	property bool active: true

	property int historyLength: 56

	property string device: ""
	property string type: ""
	property string connection: ""
	property int signalPercent: -1
	property string address: "--"

	// Bytes per second.
	property real rxRate: 0
	property real txRate: 0
	property var rxHistory: []
	property var txHistory: []

	readonly property bool connected: device.length > 0

	property real previousRx: -1
	property real previousTx: -1
	property real previousSampleMs: -1

	function parseLink(value: string): void {
		const info = {};
		for (const row of value.split("\n")) {
			const index = row.indexOf("=");
			if (index > 0)
				info[row.slice(0, index)] = row.slice(index + 1).trim();
		}
		if (info.device !== device) {
			previousRx = -1;
			previousTx = -1;
		}
		device = info.device || "";
		type = (info.type || "").toUpperCase();
		connection = info.connection || "";
		signalPercent = info.signal ? Number.parseInt(info.signal, 10) : -1;
		address = info.address || "--";
	}

	function parseTraffic(value: string): void {
		if (!connected)
			return;
		const row = value.split("\n").find(line => line.trim().startsWith(device + ":"));
		if (!row)
			return;

		const fields = row.split(":")[1].trim().split(/\s+/);
		const rx = Number.parseFloat(fields[0]);
		const tx = Number.parseFloat(fields[8]);
		const now = Date.now();

		if (previousRx >= 0 && now > previousSampleMs) {
			const seconds = (now - previousSampleMs) / 1000;
			rxRate = Math.max(0, (rx - previousRx) / seconds);
			txRate = Math.max(0, (tx - previousTx) / seconds);
			rxHistory = rxHistory.concat([rxRate]).slice(-historyLength);
			txHistory = txHistory.concat([txRate]).slice(-historyLength);
		}
		previousRx = rx;
		previousTx = tx;
		previousSampleMs = now;
	}

	Timer {
		interval: 10000
		running: root.active
		repeat: true
		triggeredOnStart: true
		onTriggered: if (!linkProcess.running) linkProcess.running = true
	}

	Timer {
		interval: 2000
		running: root.active
		repeat: true
		onTriggered: trafficFile.reload()
	}

	Process {
		id: linkProcess

		// First connected non-loopback device, as "key=value" lines.
		command: ["bash", "-c", "line=$(nmcli -t -f DEVICE,TYPE,STATE,CONNECTION device status 2>/dev/null | awk -F: '$3 == \"connected\" && $2 != \"loopback\" { print; exit }'); [ -n \"$line\" ] || exit 0; dev=${line%%:*}; rest=${line#*:}; type=${rest%%:*}; conn=${line#*:*:*:}; echo \"device=$dev\"; echo \"type=$type\"; echo \"connection=$conn\"; if [ \"$type\" = wifi ]; then echo \"signal=$(nmcli -t -f IN-USE,SIGNAL device wifi list --rescan no 2>/dev/null | awk -F: '$1 == \"*\" { print $2; exit }')\"; fi; echo \"address=$(ip -4 -o addr show dev \"$dev\" 2>/dev/null | awk '{ split($4, a, \"/\"); print a[1]; exit }')\""]
		stdout: StdioCollector {
			onStreamFinished: root.parseLink(text)
		}
	}

	FileView {
		id: trafficFile

		path: "/proc/net/dev"
		preload: true
		blockLoading: true
		printErrors: false
		onLoaded: root.parseTraffic(text())
	}
}
