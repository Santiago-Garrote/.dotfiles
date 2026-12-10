.pragma library

// Character-grid canvas for the ASCII console look.
//
// A grid is a fixed matrix of cells, each holding one character and a style
// role ("", "accent", "muted", "error", "inverse"). Drawing helpers only
// write cells; `toHtml` turns the grid into Qt rich text, mapping roles to
// theme colors at the very end so this file never knows a hex value.
//
// Only plain ASCII (plus a few Latin-1 symbols like "°") is drawn: block and
// box-drawing glyphs are not guaranteed to share the monospace advance width.

function grid(cols, rows) {
	const cells = [];
	for (let y = 0; y < rows; y++) {
		const row = [];
		for (let x = 0; x < cols; x++)
			row.push([" ", ""]);
		cells.push(row);
	}
	return { cols: cols, rows: rows, cells: cells };
}

function put(g, x, y, text, role) {
	const chars = String(text);
	if (y < 0 || y >= g.rows)
		return;
	for (let i = 0; i < chars.length; i++) {
		const cx = x + i;
		if (cx >= 0 && cx < g.cols)
			g.cells[y][cx] = [chars[i], role || ""];
	}
}

// +- TITLE ----+
// |            |
// +------------+
function box(g, x, y, w, h, title, role, titleRole) {
	const edge = "+" + "-".repeat(Math.max(0, w - 2)) + "+";
	put(g, x, y, edge, role);
	put(g, x, y + h - 1, edge, role);
	for (let r = 1; r < h - 1; r++) {
		put(g, x, y + r, "|", role);
		put(g, x + w - 1, y + r, "|", role);
	}
	if (title)
		put(g, x + 2, y, " " + title + " ", titleRole || "accent");
}

// [######......]
function meter(percent, width) {
	const p = Math.max(0, Math.min(100, percent || 0));
	const filled = Math.round(p / 100 * width);
	return "[" + "#".repeat(filled) + ".".repeat(width - filled) + "]";
}

// "LABEL ........ VALUE" padded to exactly `width` characters.
function dots(label, value, width) {
	const text = String(value);
	const gap = Math.max(1, width - label.length - text.length - 2);
	return label + " " + ".".repeat(gap) + " " + text;
}

function pad(value, width) {
	return String(Math.round(value)).padStart(width || 2, "0");
}

// Oscilloscope-style plot inside a titled box.
// series: [{ data: [numbers], glyph: "*", role: "accent", fill: true }]
// The plot area is `width` samples wide; older samples scroll off the left.
function graph(g, x, y, width, height, series, max, title, footer) {
	const labelWidth = 5;
	box(g, x, y, width + labelWidth + 3, height + 3, title);
	for (let r = 0; r < height; r++) {
		const label = r === 0 ? String(max).padStart(4) : (r === height - 1 ? "   0" : "    ");
		put(g, x + 1, y + 1 + r, label + "|", "muted");
	}
	const plotX = x + labelWidth + 1;
	for (const s of series) {
		const data = s.data.slice(-width);
		const offset = width - data.length;
		for (let i = 0; i < data.length; i++) {
			const level = Math.max(0, Math.min(height - 1, Math.round(data[i] / max * (height - 1))));
			const top = y + height - level;
			if (s.fill) {
				for (let r = top + 1; r <= y + height; r++)
					put(g, plotX + offset + i, r, ":", "muted");
			}
			put(g, plotX + offset + i, top, s.glyph, s.role);
		}
	}
	if (footer)
		put(g, plotX, y + height + 1, footer, "muted");
}

function escapeChar(ch) {
	if (ch === " ")
		return "&nbsp;";
	if (ch === "&")
		return "&amp;";
	if (ch === "<")
		return "&lt;";
	if (ch === ">")
		return "&gt;";
	return ch;
}

// colors: { foreground, accent, muted, error, background }
function toHtml(g, colors) {
	const styles = {
		"": "color:" + colors.foreground,
		accent: "color:" + colors.accent,
		muted: "color:" + colors.muted,
		error: "color:" + colors.error,
		inverse: "color:" + colors.background + ";background-color:" + colors.accent
	};

	const lines = [];
	for (const row of g.cells) {
		let line = "";
		let role = null;
		let run = "";
		const flush = () => {
			if (run.length > 0)
				line += "<span style=\"" + styles[role] + "\">" + run + "</span>";
			run = "";
		};
		for (const cell of row) {
			if (cell[1] !== role) {
				flush();
				role = cell[1];
			}
			run += escapeChar(cell[0]);
		}
		flush();
		lines.push(line);
	}
	return lines.join("<br>");
}
