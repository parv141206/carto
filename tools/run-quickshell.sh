#!/usr/bin/env bash
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export LD_LIBRARY_PATH="$SCRIPT_DIR/usr/lib:$LD_LIBRARY_PATH"
export QML2_IMPORT_PATH="$SCRIPT_DIR/usr/lib/qt6/qml:$QML2_IMPORT_PATH"
export QML_XHR_ALLOW_FILE_READ=1

if [ -z "$HYPRLAND_INSTANCE_SIGNATURE" ] && [ -d "$XDG_RUNTIME_DIR/hypr" ]; then
    export HYPRLAND_INSTANCE_SIGNATURE="$(ls -t "$XDG_RUNTIME_DIR/hypr" 2>/dev/null | head -n1)"
fi

exec "$SCRIPT_DIR/usr/bin/quickshell" "$@"
