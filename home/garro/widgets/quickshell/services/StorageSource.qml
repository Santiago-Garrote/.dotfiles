import QtQuick
import Quickshell
import Quickshell.Io

// Usage of the filesystem holding `mountPath`.
Scope {
	id: root

	property bool active: true
	property string mountPath: "/home"

	property int percent: 0
	property string used: "--"
	property string total: "--"

	Timer {
		interval: 60000
		running: root.active
		repeat: true
		triggeredOnStart: true
		onTriggered: if (!storageProcess.running) storageProcess.running = true
	}

	Process {
		id: storageProcess

		command: ["df", "-P", "-h", root.mountPath]
		stdout: StdioCollector {
			onStreamFinished: {
				const rows = text.trim().split("\n");
				const fields = rows.length > 1 ? rows[1].trim().split(/\s+/) : [];
				if (fields.length < 5)
					return;
				root.total = fields[1];
				root.used = fields[2];
				root.percent = Number.parseInt(fields[4], 10) || 0;
			}
		}
	}
}
