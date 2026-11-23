#!/usr/bin/env bash
# =============================================================================
# Carto installer.
#
#   ./tools/install.sh            # install helper scripts + default config
#   ./tools/install.sh --check    # report what is missing, change nothing
#
# Installs the carto-* helpers from tools/bin into ~/.local/bin as symlinks
# back into this checkout, so editing a script in the repo takes effect at once
# and there is never a second, diverging copy.
# =============================================================================
set -uo pipefail

ROOT="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/.." && pwd)"
BIN_DIR="${HOME}/.local/bin"
CONFIG_DIR="${HOME}/.config/carto"
CHECK_ONLY=0
[ "${1:-}" = "--check" ] && CHECK_ONLY=1

say()  { printf '  %s\n' "$*"; }
ok()   { printf '  \033[32mok\033[0m   %s\n' "$*"; }
warn() { printf '  \033[33mwarn\033[0m %s\n' "$*"; }
bad()  { printf '  \033[31mmiss\033[0m %s\n' "$*"; }

echo
echo "Carto installer — $ROOT"
echo

# --- Runtime dependencies ----------------------------------------------------
echo "[dependencies]"
REQUIRED=(hyprctl)
OPTIONAL=(quickshell brightnessctl wpctl powerprofilesctl hyprsunset wf-recorder grim slurp wl-copy cliphist rofi matugen jq notify-send)

missing_required=0
for cmd in "${REQUIRED[@]}"; do
    if command -v "$cmd" >/dev/null 2>&1; then ok "$cmd"; else bad "$cmd (required)"; missing_required=1; fi
done
for cmd in "${OPTIONAL[@]}"; do
    if command -v "$cmd" >/dev/null 2>&1; then ok "$cmd"; else warn "$cmd (optional — the feature using it will be inert)"; fi
done

if [ ! -x "$ROOT/tools/usr/bin/quickshell" ] && ! command -v quickshell >/dev/null 2>&1; then
    bad "no quickshell binary (neither tools/usr/bin/quickshell nor one on PATH)"
    missing_required=1
fi

# --- Fonts -------------------------------------------------------------------
echo
echo "[fonts]"
for f in UnifrakturMaguntia.ttf Cinzel.ttf IndieFlower.ttf; do
    if [ -f "$ROOT/shell/assets/fonts/$f" ]; then ok "bundled $f"; else bad "shell/assets/fonts/$f"; fi
done
# Note: no `grep -q` in these pipelines. It exits as soon as it matches, the
# writer takes SIGPIPE, and `pipefail` then reports the whole pipeline failed —
# so a font that IS installed reads as missing. Plain grep consumes all input.
MONO_FAMILY="FiraCode Nerd Font Mono"
families="$(fc-list : family 2>/dev/null | tr ',' '\n' | sort -u)"
if printf '%s\n' "$families" | grep -Fx "$MONO_FAMILY" >/dev/null 2>&1; then
    ok "$MONO_FAMILY (frame icon font)"
elif printf '%s\n' "$families" | grep -i "nerd font" >/dev/null 2>&1; then
    warn "a Nerd Font is installed but not '$MONO_FAMILY' — set theming.fontMono or install ttf-firacode-nerd"
else
    warn "no Nerd Font found — frame icons will render as boxes (install ttf-firacode-nerd)"
fi

# --- Themes ------------------------------------------------------------------
echo
echo "[themes]"
if [ -f "$ROOT/config/themes/index.json" ]; then
    count=$(grep -c '"' "$ROOT/config/themes/index.json" 2>/dev/null || echo 0)
    ok "config/themes/index.json ($count entries)"
else
    bad "config/themes/index.json"
fi

if [ "$CHECK_ONLY" = "1" ]; then
    echo
    [ "$missing_required" = "1" ] && echo "Required pieces are missing (see above)." || echo "All required pieces present."
    exit "$missing_required"
fi

# --- Install helper scripts --------------------------------------------------
echo
echo "[helpers] -> $BIN_DIR"
mkdir -p "$BIN_DIR"
# carto-* plus the rice switcher, which is shared with any other rice
# installed alongside Carto (see RICES.md).
for src in "$ROOT"/tools/bin/carto-* "$ROOT"/tools/bin/rice "$ROOT"/tools/bin/rice-glyph; do
    [ -e "$src" ] || continue
    name="$(basename "$src")"
    dest="$BIN_DIR/$name"
    if [ -e "$dest" ] && [ ! -L "$dest" ]; then
        cp -n "$dest" "$dest.pre-carto" 2>/dev/null && warn "kept your previous $name as $name.pre-carto"
    fi
    ln -sfn "$src" "$dest"
    ok "$name"
done

# --- Default config ----------------------------------------------------------
echo
echo "[config] -> $CONFIG_DIR"
mkdir -p "$CONFIG_DIR"
if [ -f "$CONFIG_DIR/config.json" ]; then
    ok "config.json already exists — left untouched"
else
    cp "$ROOT/config/config.default.json" "$CONFIG_DIR/config.json"
    ok "config.json seeded from config/config.default.json"
fi

echo
echo "Done. Start the shell with:  carto-shell"
echo "Sanity check at any time:    ./tools/selftest.sh"
echo
case ":$PATH:" in
    *":$BIN_DIR:"*) ;;
    *) warn "$BIN_DIR is not on your PATH" ;;
esac
