import QtQuick
import Quickshell.Hyprland._Ipc
import "../ascii/Stations.js" as Stations
import "../components"

// Left-hand console panel: renders the active station as an ASCII grid, with
// the binary chronometer and function-key strip as a fixed footer.
//
// Data flow: telemetry services -> snapshot() (plain object) ->
// Stations.render() (pure JS) -> rich text. Rendering runs on a timer only
// while the panel is visible.
Item {
	id: root

	required property QtObject theme
	required property QtObject ship
	required property QtObject telemetry

	property bool running: true

	readonly property int columns: 62
	readonly property int rows: Math.max(1, Math.floor(height / metrics.height))

	implicitWidth: Math.ceil(columns * metrics.advanceWidth("M"))

	function sectors(): var {
		const workspaces = Hyprland.workspaces.values.filter(ws => ws.id > 0);
		const highest = workspaces.reduce((max, ws) => Math.max(max, ws.id), 0);
		const result = [];
		for (let id = 1; id <= Math.min(9, Math.max(6, highest)); id++) {
			const ws = workspaces.find(item => item.id === id);
			const windows = ws ? ws.toplevels.values.map(toplevel => {
				const info = toplevel.lastIpcObject;
				return (info && info.class ? info.class : toplevel.title || "window").toLowerCase();
			}) : [];
			result.push({ id: id, windows: windows });
		}
		return result;
	}

	function snapshot(): var {
		const t = root.telemetry;
		const focused = Hyprland.focusedWorkspace;
		const sectorList = sectors();
		const focusedSector = focused ? focused.id : 1;
		const current = sectorList.find(sector => sector.id === focusedSector);
		const now = new Date();
		return {
			designation: root.ship.designation,
			station: root.ship.station,
			wide: root.ship.wide,
			keys: root.ship.functionKeys,
			clock: { hours: now.getHours(), minutes: now.getMinutes(), seconds: now.getSeconds() },
			cpu: { percent: t.cpu.percent, frequencyMhz: t.cpu.frequencyMhz, history: t.cpu.history },
			gpu: { available: t.gpu.available, percent: t.gpu.percent },
			memory: { percent: t.memory.percent, usedGiB: t.memory.usedGiB, swapPercent: t.memory.swapPercent, swapTotalGiB: t.memory.swapTotalGiB },
			thermal: { temperatureC: t.thermal.temperatureC, fanRpm: t.thermal.fanRpm, hasFan: t.thermal.hasFan, history: t.thermal.history },
			power: { present: t.power.present, percent: t.power.percent, status: t.power.status, charging: t.power.charging, healthPercent: t.power.healthPercent, drawWatts: t.power.drawWatts, cycles: t.power.cycles, remaining: t.power.remaining },
			storage: { percent: t.storage.percent },
			network: { connected: t.network.connected, device: t.network.device, type: t.network.type, connection: t.network.connection, signalPercent: t.network.signalPercent, address: t.network.address, rxRate: t.network.rxRate, txRate: t.network.txRate, rxHistory: t.network.rxHistory, txHistory: t.network.txHistory },
			tailnet: { running: t.tailnet.running, peers: t.tailnet.peers },
			audio: { peaks: t.audio.peaks || [], muted: t.audio.muted, volumePercent: t.audio.volumePercent, micPercent: t.audio.micPercent, micMuted: t.audio.micMuted, devices: t.audio.devices },
			sectors: sectorList,
			focusedSector: focusedSector,
			focusedWindows: current ? current.windows.length : 0,
			monitor: focused && focused.monitor ? focused.monitor.name : "--"
		};
	}

	function render(): void {
		const c = root.theme.colors;
		grid.text = Stations.render(root.ship.station, snapshot(), root.columns, root.rows, {
			foreground: c.foreground.toString(),
			accent: c.accent.toString(),
			muted: c.muted.toString(),
			error: c.error.toString(),
			background: c.background.toString()
		});
	}

	FontMetrics {
		id: metrics

		font: grid.font
	}

	Timer {
		// The SND station shows live peaks, so it refreshes faster.
		interval: root.ship.station === "SND" ? 150 : 1000
		running: root.running && root.visible
		repeat: true
		triggeredOnStart: true
		onTriggered: root.render()
	}

	Connections {
		target: root.ship

		function onStationChanged(): void {
			root.render();
		}
	}

	ConsoleText {
		id: grid

		theme: root.theme
		anchors.fill: parent
		textFormat: Text.RichText
		lineHeightMode: Text.FixedHeight
		lineHeight: metrics.height
		clip: true

		layer.enabled: root.theme.effects.glowOpacity > 0
		layer.effect: GlowEffect {
			theme: root.theme
		}
	}
}
