import Quickshell
import QtQuick
import "layout"
import "services"
import "state"

Scope {
	Theme {
		id: theme
	}

	ShipState {
		id: ship
	}

	Telemetry {
		id: telemetry

		// Detailed sources only poll while the console is on screen.
		detailed: desktop.widgetsVisible
		audioMetering: desktop.widgetsVisible && ship.station === "SND" && !ship.wide
	}

	Bar {
		theme: theme
		ship: ship
		telemetry: telemetry
	}

	Desktop {
		id: desktop

		theme: theme
		ship: ship
		telemetry: telemetry
	}

	Launcher {
		theme: theme
		ship: ship
	}
}
