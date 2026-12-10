import QtQuick
import Quickshell
import Quickshell.Io

// CPU load from /proc/stat deltas plus average core frequency.
Scope {
	id: root

	property bool active: true
	property int historyLength: 56

	property int percent: 0
	property int frequencyMhz: 0
	property var history: []

	property real previousIdle: -1
	property real previousTotal: -1

	function parseStat(value: string): void {
		const fields = value.split("\n")[0].trim().split(/\s+/);
		if (fields.length < 8 || fields[0] !== "cpu")
			return;

		const numbers = fields.slice(1, 9).map(field => Number.parseInt(field, 10) || 0);
		const total = numbers.reduce((sum, n) => sum + n, 0);
		const idle = numbers[3] + numbers[4];

		if (previousTotal >= 0 && total > previousTotal) {
			percent = Math.max(0, Math.min(100, Math.round((1 - (idle - previousIdle) / (total - previousTotal)) * 100)));
			history = history.concat([percent]).slice(-historyLength);
		}
		previousTotal = total;
		previousIdle = idle;
	}

	Timer {
		interval: 2000
		running: true
		repeat: true
		triggeredOnStart: true
		onTriggered: {
			statFile.reload();
			if (root.active && !frequencyProcess.running)
				frequencyProcess.running = true;
		}
	}

	FileView {
		id: statFile

		path: "/proc/stat"
		preload: true
		blockLoading: true
		printErrors: false
		onLoaded: root.parseStat(text())
	}

	Process {
		id: frequencyProcess

		command: ["bash", "-c", "sum=0; n=0; for f in /sys/devices/system/cpu/cpufreq/policy*/scaling_cur_freq; do [ -r \"$f\" ] || continue; sum=$((sum + $(cat \"$f\"))); n=$((n + 1)); done; [ \"$n\" -gt 0 ] && echo $((sum / n / 1000)) || echo 0"]
		stdout: StdioCollector {
			onStreamFinished: root.frequencyMhz = Number.parseInt(text.trim(), 10) || 0
		}
	}
}
