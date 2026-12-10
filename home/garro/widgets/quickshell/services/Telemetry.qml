import QtQuick
import Quickshell

// One shared instance of every data source, so the bar and the desktop read
// the same samples instead of each polling the system on their own.
//
// `detailed` gates the sources only the desktop station panel shows; the
// bar's readouts (CPU, memory, network, power) always run.
Scope {
	id: root

	property bool detailed: false
	property bool audioMetering: false

	readonly property CpuSource cpu: CpuSource {
		active: root.detailed
	}
	readonly property MemorySource memory: MemorySource {}
	readonly property GpuSource gpu: GpuSource {
		active: root.detailed
	}
	readonly property ThermalSource thermal: ThermalSource {
		active: root.detailed
	}
	readonly property PowerSource power: PowerSource {}
	readonly property StorageSource storage: StorageSource {
		active: root.detailed
	}
	readonly property NetworkSource network: NetworkSource {}
	readonly property TailnetSource tailnet: TailnetSource {
		active: root.detailed
	}
	readonly property AudioSource audio: AudioSource {
		metering: root.audioMetering
	}
}
