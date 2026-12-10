import QtQuick
import KvitTerm
import "../components"

// The console's crew terminal: a real shell (KvitTerm) in a plain frame with
// an ASCII header. Function keys are offered to `keyFilter` before the shell
// sees them, so F2-F9 drive the console while the terminal has focus.
Item {
	id: root

	required property QtObject theme

	property string status: ""
	// function(key: int): bool -- return true to consume the key.
	property var keyFilter: null

	readonly property int framePadding: root.theme.spacing.medium

	Item {
		id: header

		anchors {
			top: parent.top
			left: parent.left
			right: parent.right
		}
		height: title.implicitHeight

		layer.enabled: root.theme.effects.glowOpacity > 0
		layer.effect: GlowEffect {
			theme: root.theme
		}

		ConsoleText {
			id: title

			theme: root.theme
			color: root.theme.colors.accent
			text: "HOST INTERFACE -- CREW TERMINAL 01"
		}

		ConsoleText {
			anchors.right: parent.right
			theme: root.theme
			color: root.theme.colors.accent
			text: root.status
		}
	}

	Rectangle {
		id: frame

		anchors {
			top: header.bottom
			topMargin: root.theme.spacing.medium
			left: parent.left
			right: parent.right
			bottom: parent.bottom
		}
		color: "transparent"
		border.color: root.theme.colors.border
		border.width: root.theme.borderWidth

		TerminalView {
			id: terminal

			anchors.fill: parent
			anchors.margins: root.framePadding
			focus: true

			font.family: root.theme.fonts.monospace
			font.pointSize: root.theme.fontSizes.medium

			Keys.priority: Keys.BeforeItem
			Keys.onPressed: event => {
				if (root.keyFilter !== null && root.keyFilter(event.key))
					event.accepted = true;
			}

			// No panel fill: text sits directly on the console background.
			palette: TerminalPalette {
				background: "transparent"
				foreground: root.theme.colors.foreground

				// A monochrome-amber ANSI palette so default shell coloring
				// (e.g. bash's green user@host prompt) doesn't clash with
				// the rest of the theme; red is kept distinct since it's
				// the one color meant to still read as a deliberate signal
				// (errors).
				ansiColors: [
					root.theme.colors.background,
					root.theme.colors.error,
					root.theme.colors.accent,
					root.theme.colors.accent,
					root.theme.colors.muted,
					root.theme.colors.accent,
					root.theme.colors.muted,
					root.theme.colors.foreground,
					root.theme.colors.border,
					root.theme.colors.error,
					root.theme.colors.accent,
					root.theme.colors.accent,
					root.theme.colors.muted,
					root.theme.colors.accent,
					root.theme.colors.muted,
					root.theme.colors.foreground
				]
			}

			session: TerminalSession {
				scrollbackLimit: 10000
			}
		}
	}
}
