import QtQuick
import Quickshell
import Quickshell.Io

// Hottest hwmon temperature sensor and fastest fan.
Scope {
	id: root

	property bool active: true
	property int historyLength: 56

	property int temperatureC: 0
	property int fanRpm: 0
	property bool hasFan: false
	property var history: []

	function parse(value: string): void {
		const fields = value.trim().split(/\s+/);
		if (fields.length < 3)
			return;
		temperatureC = Number.parseInt(fields[0], 10) || 0;
		fanRpm = Number.parseInt(fields[1], 10) || 0;
		hasFan = fields[2] !== "0";
		history = history.concat([temperatureC]).slice(-historyLength);
	}

	Timer {
		interval: 3000
		running: root.active
		repeat: true
		triggeredOnStart: true
		onTriggered: if (!thermalProcess.running) thermalProcess.running = true
	}

	Process {
		id: thermalProcess

		// Prints "<max temp C> <max fan rpm> <fan count>".
		command: ["bash", "-c", "t=0; for f in /sys/class/hwmon/hwmon*/temp*_input; do [ -r \"$f\" ] || continue; c=$(( $(cat \"$f\" 2>/dev/null || echo 0) / 1000 )); [ \"$c\" -gt \"$t\" ] && t=$c; done; r=0; n=0; for f in /sys/class/hwmon/hwmon*/fan*_input; do [ -r \"$f\" ] || continue; v=$(cat \"$f\" 2>/dev/null || echo 0); n=$((n + 1)); [ \"$v\" -gt \"$r\" ] && r=$v; done; echo \"$t $r $n\""]
		stdout: StdioCollector {
			onStreamFinished: root.parse(text)
		}
	}
}
