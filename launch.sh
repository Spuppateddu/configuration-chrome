#!/usr/bin/env bash
# Starts Chrome with a smaller UI; if Chrome is closed, first writes the profile settings.
# Usage: ./launch.sh [chrome args…]  |  ./launch.sh --apply-only (write, don't start)
set -uo pipefail

REPO="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"
DATA="$HOME/.config/google-chrome"
PROFILE="$DATA/Default"
VIMIUMC_ID="hfjbmagddngcpeloejdejnfgbamkjaeg"
# classic-level (a LevelDB binding) is installed here by install.sh.
export BLE_CHROME_NODE_MODULES="$HOME/.cache/chrome-config/node_modules"

CHROME_UI_SCALE=0.8
[[ -f "$REPO/chrome.local" ]] && source "$REPO/chrome.local"
# A bad value must never stop the browser from starting: fall back to 0.8.
if ! awk -v s="$CHROME_UI_SCALE" 'BEGIN { exit !(s + 0 >= 0.5 && s + 0 <= 1) }'; then
    printf '%s: CHROME_UI_SCALE=%s is not between 0.5 and 1 — using 0.8\n' \
        "${0##*/}" "$CHROME_UI_SCALE" >&2
    CHROME_UI_SCALE=0.8
fi

# SingletonLock is a symlink to "<host>-<pid>" and survives a crash, so check the pid.
chrome_running() {
    local target
    target="$(readlink "$DATA/SingletonLock" 2>/dev/null)" || return 1
    kill -0 "${target##*-}" 2>/dev/null
}

apply_prefs() {
    local prefs="$PROFILE/Preferences" tmp zoom
    command -v jq >/dev/null || { echo "jq not found — profile prefs skipped" >&2; return 1; }
    mkdir -p "$PROFILE"
    [[ -s "$prefs" ]] || echo '{}' > "$prefs"
    # Zoom = 1 / scale keeps pages at normal size. Chrome stores it as a level: zoom = 1.2^level.
    zoom="$(awk -v s="$CHROME_UI_SCALE" 'BEGIN { printf "%.10f", log(1 / s) / log(1.2) }')"
    # Full URL in the address bar; exit_type=Normal hides "Restore pages?" after a reboot.
    tmp="$(mktemp "$PROFILE/.Preferences.XXXXXX")"
    if jq --argjson zoom "$zoom" '
        .partition.default_zoom_level.x = $zoom
        | .omnibox.prevent_url_elisions = true
        | .profile.exit_type = "Normal"
        | .profile.exited_cleanly = true
    ' "$prefs" > "$tmp"; then
        if cmp -s "$tmp" "$prefs"; then rm -f "$tmp"; echo "prefs unchanged"
        else mv "$tmp" "$prefs"; echo "prefs written"; fi
    else
        rm -f "$tmp"; echo "could not parse $prefs — left it alone" >&2; return 1
    fi
}

apply_vimium_c() {
    # install.sh records the extensions you chose; no Vimium C there means nothing to write.
    local chosen="$HOME/.cache/chrome-config/extensions"
    if [[ -f "$chosen" ]] && ! grep -Fxq vimium-c "$chosen"; then echo "vimium-c not chosen"; return 0; fi
    [[ -d "$BLE_CHROME_NODE_MODULES/classic-level" ]] && command -v node >/dev/null \
        || { echo "classic-level not installed — run install.sh; Vimium C settings skipped" >&2; return 1; }
    printf 'vimium-c settings %s\n' "$(node "$REPO/vimium-c-sync.mjs" \
        "$PROFILE/Sync Extension Settings/$VIMIUMC_ID" "$REPO/vimium-c-settings.json" \
        "$REPO/vimium-c-colors.local.css" "$PROFILE/Local Extension Settings/$VIMIUMC_ID" | paste -sd, -)"
}

apply_only=false
[[ "${1:-}" == --apply-only ]] && { apply_only=true; shift; }

if chrome_running; then
    # Chrome is open: new windows join the running one, nothing to write.
    [[ "$apply_only" == true ]] && { echo "Chrome is running — close it first"; exit 3; }
else
    status=0
    apply_prefs || status=1
    apply_vimium_c || status=1
    [[ "$apply_only" == true ]] && exit "$status"
fi

exec /usr/bin/google-chrome-stable --force-device-scale-factor="$CHROME_UI_SCALE" "$@"
