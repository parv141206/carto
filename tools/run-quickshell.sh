#!/usr/bin/env bash
# Launch the Carto shell under Quickshell.
#
# Carto renders on the Intel iGPU (AGENTS.md section 2). Hyprland's config
# exports the NVIDIA PRIME offload variables to every child process, so a shell
# started from a normal terminal would otherwise come up on the discrete GPU.
# Those variables are scrubbed here and Mesa is pinned explicitly, so the shell
# lands on the iGPU no matter what environment it was launched from.
#
# Set CARTO_ALLOW_DGPU=1 to skip this and use whatever the environment says.
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# --- Pick the Quickshell binary ----------------------------------------------
# Carto needs Quickshell >= 0.3. It used to ship a vendored 0.3.1 build in
# tools/usr because the distro only had 0.2.0. Quickshell is now packaged at
# 0.3.2, so the system binary is preferred; the vendored tree is a fallback.
#
# The vendored tree carries its own Qt Quick libraries. Those are pinned to the
# Qt they were built against, so loading them against a newer system Qt dies
# with "undefined symbol: ...QtPrivate_6_11_2". LD_LIBRARY_PATH is therefore
# set ONLY when actually falling back to the vendored build.
# NEVER resolve "quickshell" through PATH. ~/.local/bin/quickshell is a wrapper
# that execs THIS script, and ~/.local/bin sorts ahead of /usr/bin, so a PATH
# lookup here recurses into itself and fork-bombs the session. Absolute paths
# only, plus a guard that aborts if we somehow re-enter.
if [ -n "${CARTO_QS_RUNNING:-}" ]; then
    echo "run-quickshell.sh: re-entered itself (PATH loop) - aborting." >&2
    exit 1
fi
export CARTO_QS_RUNNING=1

SYSTEM_QS=/usr/bin/quickshell

qs_version_ok() {
    [ -x "$1" ] || return 1
    local v major rest minor
    v="$("$1" --version 2>/dev/null | grep -oE '[0-9]+\.[0-9]+(\.[0-9]+)?' | head -1)"
    [ -n "$v" ] || return 1
    major="${v%%.*}"; rest="${v#*.}"; minor="${rest%%.*}"
    [ "$major" -gt 0 ] 2>/dev/null && return 0
    [ "$major" -eq 0 ] 2>/dev/null && [ "$minor" -ge 3 ] 2>/dev/null && return 0
    return 1
}

QS_BIN=""
if qs_version_ok "$SYSTEM_QS"; then
    QS_BIN="$SYSTEM_QS"
elif [ -x "$SCRIPT_DIR/usr/bin/quickshell" ] && qs_version_ok "$SCRIPT_DIR/usr/bin/quickshell"; then
    QS_BIN="$SCRIPT_DIR/usr/bin/quickshell"
    export LD_LIBRARY_PATH="$SCRIPT_DIR/usr/lib:$LD_LIBRARY_PATH"
    export QML2_IMPORT_PATH="$SCRIPT_DIR/usr/lib/qt6/qml:$QML2_IMPORT_PATH"
fi

if [ -z "$QS_BIN" ]; then
    echo "run-quickshell.sh: no usable Quickshell (need >= 0.3)." >&2
    echo "  system $SYSTEM_QS: $("$SYSTEM_QS" --version 2>&1 | head -1)" >&2
    echo "  fix:   yay -S quickshell-git" >&2
    exit 1
fi

if [ -z "${CARTO_ALLOW_DGPU:-}" ]; then
    unset __NV_PRIME_RENDER_OFFLOAD
    unset __NV_PRIME_RENDER_OFFLOAD_PROVIDER
    unset __GLX_VENDOR_LIBRARY_NAME
    unset __VK_LAYER_NV_optimus
    unset VK_ICD_FILENAMES
    unset DRI_PRIME

    # Force the Mesa EGL vendor. NVIDIA's 10_nvidia.json sorts ahead of Mesa's
    # 50_mesa.json, so without this libglvnd can hand out an NVIDIA context.
    if [ -r /usr/share/glvnd/egl_vendor.d/50_mesa.json ]; then
        export __EGL_VENDOR_LIBRARY_FILENAMES=/usr/share/glvnd/egl_vendor.d/50_mesa.json
    fi

    # Hardware video decode on the Intel media stack, not nvidia's.
    export LIBVA_DRIVER_NAME=iHD

    # Pin the render node to the iGPU when we can identify it by PCI path.
    # 0000:00:02.0 is the integrated GPU on this platform.
    for node in /dev/dri/by-path/pci-0000:00:02.0-render; do
        if [ -e "$node" ]; then
            export MESA_VK_DEVICE_SELECT_FORCE_DEFAULT_DEVICE=1
            break
        fi
    done
fi

export QML_XHR_ALLOW_FILE_READ=1

if [ -z "$HYPRLAND_INSTANCE_SIGNATURE" ] && [ -d "$XDG_RUNTIME_DIR/hypr" ]; then
    export HYPRLAND_INSTANCE_SIGNATURE="$(ls -t "$XDG_RUNTIME_DIR/hypr" 2>/dev/null | head -n1)"
fi

exec "$QS_BIN" "$@"
