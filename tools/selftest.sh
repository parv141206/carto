#!/usr/bin/env bash
# Headless sanity check for the Carto shell.
#   ./tools/selftest.sh
# Runs shell/selftest.qml with all outward side effects (GTK theme rewrite,
# hyprctl, matugen, config writes) disabled, and exits non-zero on failure.
set -uo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

export CARTO_NO_SIDE_EFFECTS=1

if [ -x "$ROOT/tools/run-quickshell.sh" ] && [ -x "$ROOT/tools/usr/bin/quickshell" ]; then
    RUNNER=("$ROOT/tools/run-quickshell.sh")
elif command -v quickshell >/dev/null 2>&1; then
    RUNNER=(quickshell)
else
    echo "selftest: no quickshell binary found" >&2
    exit 127
fi

out="$(timeout 90 "${RUNNER[@]}" -p shell/selftest.qml 2>&1 | sed -e 's/\x1b\[[0-9;]*m//g')"
echo "$out" | sed -n '/=== Carto self test ===/,/^.*===.*===$/p' | sed 's/^ *DEBUG qml: //'

# Surface any QML warnings/errors the test itself did not assert on.
echo "$out" | grep -E '^\s*(ERROR|WARN)' | grep -viE 'QQmlEngine::exit' || true

if echo "$out" | grep -q '=== PASS ==='; then
    exit 0
fi
echo "selftest: FAILED" >&2
exit 1
