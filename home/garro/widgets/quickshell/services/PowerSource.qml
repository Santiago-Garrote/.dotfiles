import QtQuick
import Quickshell
import Quickshell.Io

// Battery state read straight from /sys/class/power_supply/<battery>.
// Optional attributes (power_now, cycle_count) may be missing or unreadable
// on some firmware, so every derived value has a "--" fallback.
Scope {
	id: root

	property bool active: true

	property string batteryName: "BAT0"

	property bool present: false
	property int percent: 0
	property string status: "UNKNOWN"
	property int healthPercent: -1
	property real drawWatts: -1
	property int cycles: -1
	property string remaining: "--"

	readonly property bool charging: status === "CHARGING" || status === "FULL"

	function parse(value: string): void {
		const info = {};
		for (const row of value.split("\n")) {
			const index = row.indexOf("=");
			if (index > 0)
				info[row.slice(0, index)] = row.slice(index + 1);
		}

		present = info.capacity !== undefined && info.capacity !== "";
		if (!present)
			return;

		percent = Number.parseInt(info.capacity, 10) || 0;
		status = (info.status || "UNKNOWN").toUpperCase();

		const now = Number.parseFloat(info.energy_now);
		const full = Number.parseFloat(info.energy_full);
		const design = Number.parseFloat(info.energy_full_design);
		const power = Number.parseFloat(info.power_now);

		healthPercent = full > 0 && design > 0 ? Math.round(full / design * 100) : -1;
		drawWatts = power > 0 ? power / 1e6 : -1;
		cycles = info.cycle_count ? Number.parseInt(info.cycle_count, 10) : -1;

		let hours = -1;
		if (power > 0 && status === "DISCHARGING")
			hours = now / power;
		else if (power > 0 && status === "CHARGING")
			hours = (full - now) / power;
		remaining = hours >= 0 ? String(Math.floor(hours)).padStart(2, "0") + "H " + String(Math.round(hours % 1 * 60)).padStart(2, "0") + "M" : "--";
	}

	Timer {
		interval: 10000
		running: root.active
		repeat: true
		triggeredOnStart: true
		onTriggered: if (!powerProcess.running) powerProcess.running = true
	}

	Process {
		id: powerProcess

		// One "name=value" line per attribute; unreadable ones come out empty.
		command: ["bash", "-c", "d=/sys/class/power_supply/" + root.batteryName + "; for a in capacity status energy_now energy_full energy_full_design power_now cycle_count; do echo \"$a=$(cat \"$d/$a\" 2>/dev/null)\"; done"]
		stdout: StdioCollector {
			onStreamFinished: root.parse(text)
		}
	}
}
