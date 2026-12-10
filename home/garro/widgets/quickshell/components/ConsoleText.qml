import QtQuick

// Monospace text for the ship console. Every console surface (bar, panel,
// terminal header, launcher) uses this so they share one character grid.
Text {
	required property QtObject theme

	property int size: theme.fontSizes.medium

	color: theme.colors.foreground
	font.family: theme.fonts.monospace
	font.pixelSize: size
	font.letterSpacing: 0
}
