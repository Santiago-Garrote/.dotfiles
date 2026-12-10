import QtQuick
import Quickshell
import Quickshell.Io

// RAM and swap usage from /proc/meminfo.
Scope {
	id: root

	property bool active: true

	property int percent: 0
	property real usedGiB: 0
	property real totalGiB: 0
	property int swapPercent: 0
	property real swapTotalGiB: 0

	function parse(value: string): void {
		const info = {};
		for (const row of value.split("\n")) {
			const fields = row.trim().split(/\s+/);
			if (fields.length >= 2)
				info[fields[0]] = Number.parseInt(fields[1], 10);
		}

		const total = info["MemTotal:"] || 0;
		const available = info["MemAvailable:"];
		if (total > 0 && available !== undefined) {
			percent = Math.round((total - available) / total * 100);
			usedGiB = (total - available) / 1048576;
			totalGiB = total / 1048576;
		}

		const swapTotal = info["SwapTotal:"] || 0;
		swapTotalGiB = swapTotal / 1048576;
		swapPercent = swapTotal > 0 ? Math.round((swapTotal - (info["SwapFree:"] || 0)) / swapTotal * 100) : 0;
	}

	Timer {
		interval: 5000
		running: root.active
		repeat: true
		triggeredOnStart: true
		onTriggered: memoryFile.reload()
	}

	FileView {
		id: memoryFile

		path: "/proc/meminfo"
		preload: true
		blockLoading: true
		printErrors: false
		onLoaded: root.parse(text())
	}
}
