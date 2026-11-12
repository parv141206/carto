#!/usr/bin/env bash
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Clean up any previous test instances
pkill -f "Hyprland -c $SCRIPT_DIR/test-hyprland.conf" 2>/dev/null || true
pkill -f "$SCRIPT_DIR/shell/shell.qml" 2>/dev/null || true
sleep 0.5

export WAYLAND_DISPLAY=wayland-0
export DISPLAY=:0
export XDG_RUNTIME_DIR="/run/user/$(id -u)"

echo "Spawning nested Hyprland on GNOME..."
exec Hyprland -c "$SCRIPT_DIR/test-hyprland.conf"
