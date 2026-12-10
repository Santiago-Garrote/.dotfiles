import QtQuick
import Quickshell
import Quickshell.Io

// GPU busy percentage from the first DRM card exposing gpu_busy_percent.
// Reports available=false when no card exposes it.
Scope {
	id: root

	property bool active: true

	property bool available: false
	property int percent: 0

	Timer {
		interval: 2000
		running: root.active
		repeat: true
		triggeredOnStart: true
		onTriggered: if (!gpuProcess.running) gpuProcess.running = true
	}

	Process {
		id: gpuProcess

		command: ["bash", "-c", "for f in /sys/class/drm/card*/device/gpu_busy_percent; do [ -r \"$f\" ] && cat \"$f\" && exit 0; done; echo -1"]
		stdout: StdioCollector {
			onStreamFinished: {
				const value = Number.parseInt(text.trim(), 10);
				root.available = !Number.isNaN(value) && value >= 0;
				root.percent = root.available ? Math.min(100, value) : 0;
			}
		}
	}
}
