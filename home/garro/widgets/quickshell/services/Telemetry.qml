import QtQuick
import Quickshell

// One shared instance of every data source, so the console panel and any
// future consumer read the same samples instead of each polling on its own.
//
// `detailed` is true while the console is on screen; every source stops
// polling while it is hidden, so nothing runs behind your windows.
Scope {
	id: root

	property bool detailed: false
	property bool audioMetering: false

	readonly property CpuSource cpu: CpuSource {
		active: root.detailed
	}
	readonly property MemorySource memory: MemorySource {
		active: root.detailed
	}
	readonly property GpuSource gpu: GpuSource {
		active: root.detailed
	}
	readonly property ThermalSource thermal: ThermalSource {
		active: root.detailed
	}
	readonly property PowerSource power: PowerSource {
		active: root.detailed
	}
	readonly property StorageSource storage: StorageSource {
		active: root.detailed
	}
	readonly property NetworkSource network: NetworkSource {
		active: root.detailed
	}
	readonly property TailnetSource tailnet: TailnetSource {
		active: root.detailed
	}
	readonly property AudioSource audio: AudioSource {
		metering: root.audioMetering
	}
}
