import QtQuick
import Quickshell
import Quickshell.Services.Pipewire

// Default sink/source state from Pipewire. Live peak levels are only sampled
// while `metering` is true, since the peak monitor runs continuously.
Scope {
	id: root

	property bool metering: false

	readonly property var sink: Pipewire.defaultAudioSink
	readonly property var source: Pipewire.defaultAudioSource
	readonly property int volumePercent: sink && sink.audio ? Math.round(Math.min(1, sink.audio.volume) * 100) : -1
	readonly property bool muted: sink !== null && sink.audio !== null && sink.audio.muted
	readonly property int micPercent: source && source.audio ? Math.round(Math.min(1, source.audio.volume) * 100) : -1
	readonly property bool micMuted: source !== null && source.audio !== null && source.audio.muted
	// Per-channel peak, 0..1.
	readonly property var peaks: peakMonitor.peaks

	// Hardware endpoints only (no application streams): [{ name, sink, isDefault }]
	readonly property var devices: Pipewire.nodes.values
		.filter(node => node.audio && !node.isStream)
		.map(node => ({
			name: node.description || node.nickname || node.name,
			sink: node.isSink,
			isDefault: node === sink || node === source
		}))

	PwObjectTracker {
		objects: [root.sink, root.source].filter(node => node !== null)
	}

	PwNodePeakMonitor {
		id: peakMonitor

		node: root.sink
		enabled: root.metering && root.sink !== null
	}
}
