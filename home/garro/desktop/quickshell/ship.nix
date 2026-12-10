{ pkgs, ... }:

let
  # Command-line front end for the console's IPC handler (state/ShipState.qml),
  # so the crew terminal can drive the console it lives in.
  ship = pkgs.writeShellApplication {
    name = "ship";
    runtimeInputs = [ pkgs.quickshell ];
    text = ''
      usage() {
        echo "usage: ship <sys|nav|comms|pwr|snd|wide|launch|lock>" >&2
      }

      case "''${1:-}" in
        sys | nav | comms | pwr | snd) exec quickshell ipc call ship station "$1" ;;
        wide) exec quickshell ipc call ship toggleWide ;;
        launch) exec quickshell ipc call ship toggleLauncher ;;
        lock) exec quickshell ipc call ship lock ;;
        *)
          usage
          exit 1
          ;;
      esac
    '';
  };
in
{
  home.packages = [ ship ];
}
