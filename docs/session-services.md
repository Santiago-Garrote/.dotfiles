# Session Services

This repository avoids starting the same desktop process from multiple places.

## Current Ownership

- Hyprland owns compositor configuration, environment variables, window rules,
  and keybindings.
- Quickshell is started by its Home Manager user service
  (`home/garro/desktop/quickshell/service.nix`). It provides the desktop
  console and the launcher. There is no top bar, Waybar or hyprlauncher.
- Hyprpaper and Hypridle are started by their Home Manager service modules.
- Mako is configured by Home Manager and started through DBus activation when a
  notification service is requested.

## Quickshell

The shell layout, stations and keys are documented in
`docs/quickshell-widgets.md`. Hyprland talks to it only through IPC
(`quickshell ipc call ship ...`), so keybindings do not depend on QML
internals.

Do not also start Quickshell from a Hyprland `exec-once` entry: the user
service already owns its lifecycle.
