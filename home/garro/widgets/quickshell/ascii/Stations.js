.pragma library
.import "Ascii.js" as A

// Station renderers for the desktop console panel.
//
// Each station is a pure function (grid, snapshot) -> void. The snapshot is a
// plain object built by StationPanel.qml from the telemetry services, so the
// renderers never touch QML objects or the system directly.

const GRAPH_WIDTH = 54;

function rate(bytesPerSecond) {
	if (bytesPerSecond >= 1048576)
		return (bytesPerSecond / 1048576).toFixed(1) + " MB/S";
	return Math.round(bytesPerSecond / 1024) + " KB/S";
}

// Smallest "nice" ceiling above the data, so graphs auto-scale.
function ceiling(values, minimum) {
	const peak = Math.max.apply(null, values.concat([minimum]));
	const steps = [1, 2, 5, 10, 20, 50, 100, 200, 500, 1000];
	return steps.find(step => step >= peak) || Math.ceil(peak);
}

// Short battery state for the hull compartment.
function shortStatus(status) {
	return { CHARGING: "CHG", DISCHARGING: "DIS", FULL: "FULL", "NOT CHARGING": "HOLD" }[status] || "--";
}

function compartment(g, x, y, name, value, percent, hot) {
	A.box(g, x, y, 16, 5, name, hot ? "accent" : "", hot ? "inverse" : "accent");
	A.put(g, x + 2, y + 1, value, hot ? "accent" : "");
	if (percent !== null)
		A.put(g, x + 2, y + 2, A.meter(percent, 10), hot ? "accent" : "muted");
}

function sys(g, d) {
	// The machine drawn as a hull; compartments are live subsystems and turn
	// amber when they need attention.
	const top = 1, left = 1, right = 60;
	A.put(g, left + 6, top, "_".repeat(right - left - 11), "muted");
	for (let i = 1; i <= 4; i++) {
		A.put(g, left + 6 - i, top + i, "/", "muted");
		A.put(g, right - 5 + i - 1, top + i, "\\", "muted");
		A.put(g, left + 1 + i, top + 15 + i, "\\", "muted");
		A.put(g, right - 1 - i, top + 15 + i, "/", "muted");
	}
	for (let y = top + 5; y <= top + 15; y++) {
		A.put(g, left + 1, y, "|", "muted");
		A.put(g, right - 1, y, "|", "muted");
	}
	A.put(g, left + 6, top + 19, "-".repeat(right - left - 11), "muted");
	A.put(g, right, top + 9, "=>", "muted");
	A.put(g, right, top + 11, "=>", "muted");
	A.put(g, left - 1, top + 10, "<|", "muted");
	A.put(g, 22, top, " HULL " + d.designation + " ", "accent");

	const ghz = d.cpu.frequencyMhz > 0 ? "  " + (d.cpu.frequencyMhz / 1000).toFixed(1) + "GHZ" : "";
	compartment(g, 6, top + 3, "CPU", A.pad(d.cpu.percent) + "%" + ghz, d.cpu.percent, d.cpu.percent > 80);
	compartment(g, 23, top + 3, "GPU", d.gpu.available ? A.pad(d.gpu.percent) + "%" : "NO SENSOR", d.gpu.available ? d.gpu.percent : null, d.gpu.percent > 80);
	compartment(g, 40, top + 3, "MEM", A.pad(d.memory.percent) + "%  " + d.memory.usedGiB.toFixed(1) + "G", d.memory.percent, d.memory.percent > 85);
	compartment(g, 6, top + 9, "THERMAL", d.thermal.temperatureC + "°C", d.thermal.temperatureC, d.thermal.temperatureC > 80);
	compartment(g, 23, top + 9, "FAN", !d.thermal.hasFan ? "NO SENSOR" : (d.thermal.fanRpm > 0 ? d.thermal.fanRpm + " RPM" : "IDLE"), d.thermal.hasFan ? d.thermal.fanRpm / 50 : null, false);
	compartment(g, 40, top + 9, "POWER", A.pad(d.power.percent) + "% " + shortStatus(d.power.status), d.power.percent, d.power.percent < 20 && !d.power.charging);
	compartment(g, 14, top + 14, "DISK", A.pad(d.storage.percent) + "% /home", d.storage.percent, d.storage.percent > 90);
	compartment(g, 32, top + 14, "SWAP", d.memory.swapTotalGiB > 0 ? A.pad(d.memory.swapPercent) + "%" : "OFF", d.memory.swapTotalGiB > 0 ? d.memory.swapPercent : null, d.memory.swapPercent > 50);

	// Conduits between compartments.
	[13, 30, 47].forEach(x => A.put(g, x, top + 8, ":", "accent"));
	A.put(g, 22, top + 5, "=", "accent");
	A.put(g, 39, top + 5, "=", "accent");

	A.graph(g, 0, 23, GRAPH_WIDTH, 8, [{ data: d.cpu.history, glyph: "*", role: "accent", fill: true }], 100, "CORE LOAD %", "-" + Math.round(GRAPH_WIDTH * 2) + "S" + " ".repeat(GRAPH_WIDTH - 9) + "NOW");
}

function nav(g, d) {
	A.put(g, 0, 0, "WORKSPACE MAP -- " + d.sectors.length + " SECTORS", "accent");
	const rowsPerSector = 8;
	d.sectors.forEach((sector, i) => {
		const x = (i % 3) * 21, y = 2 + Math.floor(i / 3) * (rowsPerSector + 1);
		const focused = sector.id === d.focusedSector;
		A.box(g, x, y, 20, rowsPerSector, "SECTOR " + A.pad(sector.id), focused ? "accent" : "", focused ? "inverse" : "accent");
		if (sector.windows.length === 0)
			A.put(g, x + 2, y + 3, "-- EMPTY --", "muted");
		sector.windows.slice(0, rowsPerSector - 3).forEach((name, k) => A.put(g, x + 2, y + 2 + k, "[" + name.charAt(0).toUpperCase() + "] " + name.slice(0, 13), focused ? "accent" : ""));
		if (sector.windows.length > rowsPerSector - 3)
			A.put(g, x + 2, y + rowsPerSector - 1, "+" + (sector.windows.length - rowsPerSector + 3) + " MORE", "muted");
	});

	const y = 3 + Math.ceil(d.sectors.length / 3) * (rowsPerSector + 1);
	A.put(g, 0, y, "FOCUS VECTOR", "accent");
	A.put(g, 0, y + 2, A.dots("SECTOR", A.pad(d.focusedSector), 40));
	A.put(g, 0, y + 3, A.dots("MONITOR", d.monitor, 40));
	A.put(g, 0, y + 4, A.dots("WINDOWS", String(d.focusedWindows), 40));
	A.put(g, 0, y + 6, "CLICK A SECTOR IN THE BAR OR SUPER+N TO TRANSFER", "muted");
}

function comms(g, d) {
	const n = d.network;
	A.box(g, 0, 0, g.cols, 7, "LINK");
	if (!n.connected) {
		A.put(g, 2, 2, "NO CARRIER -- ALL LINKS DOWN", "error");
	} else {
		A.put(g, 2, 1, A.dots("IFACE", n.device + " " + n.type, 28));
		if (n.signalPercent >= 0)
			A.put(g, 32, 1, "SIG " + A.meter(n.signalPercent, 10) + " " + A.pad(n.signalPercent) + "%");
		A.put(g, 2, 2, A.dots("RX", rate(n.rxRate), 28));
		A.put(g, 2, 3, A.dots("TX", rate(n.txRate), 28));
		A.put(g, 2, 4, A.dots("ADDR", n.address, 28));
		A.put(g, 2, 5, A.dots("NET", n.connection.slice(0, 40), 58), "muted");
	}

	const rx = n.rxHistory.map(v => v / 1048576);
	const tx = n.txHistory.map(v => v / 1048576);
	A.graph(g, 0, 8, GRAPH_WIDTH, 7, [
		{ data: tx, glyph: "o", role: "muted" },
		{ data: rx, glyph: "*", role: "accent" }
	], ceiling(rx.concat(tx), 1), "TRAFFIC MB/S  * RX  o TX");

	const t = d.tailnet;
	const listTop = 19;
	const visible = Math.max(0, Math.min(t.peers.length, g.rows - listTop - 2));
	A.box(g, 0, listTop, g.cols, Math.max(visible, 1) + 2, "TAILNET CONTACTS");
	if (!t.running)
		A.put(g, 2, listTop + 1, "TAILNET OFFLINE", "muted");
	t.peers.slice(0, visible).forEach((peer, i) => {
		A.put(g, 2, listTop + 1 + i, (peer.name.slice(0, 16) + " ").padEnd(18, ".") + " " + peer.address);
		const state = peer.self ? "SELF" : (peer.online ? "ONLINE" : "OFFLINE");
		A.put(g, 50, listTop + 1 + i, state.padStart(8), peer.self ? "" : (peer.online ? "accent" : "muted"));
	});
}

function pwr(g, d) {
	const p = d.power;
	A.put(g, 0, 0, "POWER CELL -- BAT0", "accent");
	if (!p.present) {
		A.put(g, 2, 2, "NO CELL DETECTED -- EXTERNAL POWER", "muted");
	} else {
		const width = 50;
		const filled = Math.round(p.percent / 100 * width);
		A.put(g, 2, 2, "+" + "-".repeat(width + 2) + "+");
		for (let r = 0; r < 4; r++) {
			A.put(g, 2, 3 + r, "| " + " ".repeat(width) + " |" + (r === 1 || r === 2 ? "=" : ""));
			A.put(g, 4, 3 + r, "#".repeat(filled), p.percent < 20 && !p.charging ? "error" : "accent");
			A.put(g, 4 + filled, 3 + r, ".".repeat(width - filled), "muted");
		}
		A.put(g, 2, 7, "+" + "-".repeat(width + 2) + "+");
	}
	A.put(g, 2, 9, A.dots("CHARGE", A.pad(p.percent) + "%", 26));
	A.put(g, 32, 9, A.dots("STATE", p.status, 28));
	A.put(g, 2, 10, A.dots("DRAW", p.drawWatts >= 0 ? p.drawWatts.toFixed(1) + " W" : "--", 26));
	A.put(g, 32, 10, A.dots(p.status === "CHARGING" ? "TO FULL" : "RESERVE", p.remaining, 28));
	A.put(g, 2, 11, A.dots("HEALTH", p.healthPercent >= 0 ? p.healthPercent + "%" : "--", 26));
	A.put(g, 32, 11, A.dots("CYCLES", p.cycles >= 0 ? String(p.cycles) : "--", 28));

	A.graph(g, 0, 14, GRAPH_WIDTH, 8, [{ data: d.thermal.history, glyph: "*", role: "accent", fill: true }], 100, "THERMAL °C");
}

function snd(g, d) {
	const a = d.audio;
	A.put(g, 0, 0, "AUDIO -- OUTPUT LEVEL", "accent");
	const width = 44;
	["L", "R"].forEach((channel, i) => {
		const peak = a.peaks.length > i ? a.peaks[i] : (a.peaks.length > 0 ? a.peaks[0] : 0);
		const level = Math.round(Math.max(0, Math.min(1, peak)) * width);
		const y = 2 + i * 2;
		A.put(g, 2, y, channel + " [", "muted");
		A.put(g, 5, y, "=".repeat(Math.min(level, 36)), "accent");
		A.put(g, 41, y, "=".repeat(Math.max(0, level - 36)), "error");
		A.put(g, 5 + level, y, ".".repeat(width - level), "muted");
		A.put(g, 5 + width, y, "]", "muted");
	});
	A.put(g, 5, 5, a.muted ? "OUTPUT MUTED" : "LIVE PEAK, DEFAULT SINK", a.muted ? "error" : "muted");

	const listed = a.devices.slice(0, 8);
	A.box(g, 0, 8, g.cols, Math.max(listed.length, 1) + 2, "DEVICES");
	listed.forEach((device, i) => {
		A.put(g, 2, 9 + i, ((device.sink ? "OUT " : "IN  ") + device.name).slice(0, 44).padEnd(46, "."));
		A.put(g, 50, 9 + i, (device.isDefault ? "ACTIVE" : "STANDBY").padStart(8), device.isDefault ? "accent" : "muted");
	});

	const mixTop = 11 + Math.max(listed.length, 1);
	A.box(g, 0, mixTop, g.cols, 4, "MIX");
	A.put(g, 2, mixTop + 1, "MASTER  " + A.meter(Math.max(0, a.volumePercent), 30) + " " + (a.muted ? "MUTE" : Math.max(0, a.volumePercent) + "%"), a.muted ? "error" : "");
	A.put(g, 2, mixTop + 2, "MIC     " + A.meter(Math.max(0, a.micPercent), 30) + " " + (a.micMuted ? "MUTE" : Math.max(0, a.micPercent) + "%"), a.micMuted ? "muted" : "");
}

const renderers = { SYS: sys, NAV: nav, COMMS: comms, PWR: pwr, SND: snd };

// Rows reserved at the bottom of the panel for the clock and key strip.
const FOOTER_ROWS = 10;

// BCD binary clock: one column of bits per decimal digit (HH MM SS), most
// significant bit on top. Tens digits only need as many bits as their
// maximum value (2 for hours, 3 for minutes/seconds).
function chronometer(g, y, d) {
	const t = d.clock;
	const time = A.pad(t.hours) + ":" + A.pad(t.minutes) + ":" + A.pad(t.seconds);
	A.box(g, 0, y, g.cols, 8, "CHRONOMETER");
	A.put(g, g.cols - time.length - 4, y, " " + time + " ", "accent");
	A.put(g, 2, y + 1, "SECTOR " + A.pad(d.focusedSector), "muted");

	const digits = [
		{ value: Math.floor(t.hours / 10), bits: 2 }, { value: t.hours % 10, bits: 4 },
		{ value: Math.floor(t.minutes / 10), bits: 3 }, { value: t.minutes % 10, bits: 4 },
		{ value: Math.floor(t.seconds / 10), bits: 3 }, { value: t.seconds % 10, bits: 4 }
	];
	const left = 16;
	["HRS", "MIN", "SEC"].forEach((label, i) => A.put(g, left + i * 16 + 3, y + 1, label, "accent"));
	["8", "4", "2", "1"].forEach((weight, r) => A.put(g, left - 3, y + 2 + r, weight, "muted"));

	digits.forEach((digit, i) => {
		const x = left + Math.floor(i / 2) * 16 + (i % 2) * 6;
		for (let r = 0; r < 4; r++) {
			const bit = 3 - r;
			if (bit >= digit.bits)
				continue;
			const set = (digit.value >> bit & 1) === 1;
			A.put(g, x, y + 2 + r, set ? "[###]" : "[...]", set ? "accent" : "muted");
		}
		A.put(g, x + 2, y + 6, String(digit.value), "");
	});
}

// Function-key strip: the console's controls, active ones in inverse video.
function keyStrip(g, y, d) {
	let x = 0;
	for (const key of d.keys) {
		const active = key.name === "WIDE" ? d.wide : key.name === d.station && !d.wide;
		const text = key.label + " " + key.name;
		A.put(g, x, y, text, active ? "inverse" : "muted");
		x += text.length + 1;
	}
}

function render(station, snapshot, cols, rows, colors) {
	const g = A.grid(cols, rows);
	// The station sees a view of the grid without the footer rows, so list
	// lengths and graphs size themselves to the space actually available.
	const view = { cols: cols, rows: Math.max(0, rows - FOOTER_ROWS), cells: g.cells };
	(renderers[station] || sys)(view, snapshot);
	if (rows >= FOOTER_ROWS) {
		chronometer(g, rows - FOOTER_ROWS + 1, snapshot);
		keyStrip(g, rows - 1, snapshot);
	}
	return A.toHtml(g, colors);
}
