#!/usr/bin/env bash
# Self-check of scripts/configure.sh in a throwaway home: no packages, no network, no Hyprland.
set -u
here=$(cd "$(dirname "$0")/.." && pwd)
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
export HOME=$T XDG_CONFIG_HOME=$T/.config XKB_LST=$T/evdev.lst DMI_DIR=$T/dmi
unset HYPRLAND_INSTANCE_SIGNATURE
printf '! layout\n  us  English\n  ua  Ukrainian\n! variant\n' > "$XKB_LST"
mkdir -p "$DMI_DIR" "$HOME/.config/fastfetch" "$HOME/.config/matugen" "$HOME/.config/hypr/custom"
echo OTHER > "$DMI_DIR/sys_vendor"
printf '{\n  "logo": {\n    // a } in a comment\n    "padding": { "right": 2 }\n  },\n  "modules": ["os"]\n}\n' > "$HOME/.config/fastfetch/config.jsonc"
echo "post_hook = 'setsid -f x/wallpaper-theme.py >log'" > "$HOME/.config/matugen/config.toml"
echo '-- mine' > "$HOME/.config/hypr/custom/keybinds.lua"
C=$HOME/.config/hypr/custom
fail() { echo "FAIL: $*"; exit 1; }
mkdir "$T/bin"; printf '#!/bin/sh\necho libinput 1.34.0-1\n' > "$T/bin/pacman"; chmod +x "$T/bin/pacman"; export PATH="$T/bin:$PATH"
run() { printf '%s\n' "$@" | bash "$here/scripts/configure.sh" >/dev/null 2>&1; }

cp -a "$HOME/.config" "$T/before"
run "" "" "" "" ""
diff -r "$T/before" "$HOME/.config" >/dev/null || { for f in "$C"/*.lua; do [ -s "$f" ] && [ "$(cat "$f")" != "-- mine" ] && fail "Enter changed $f"; done; }

run "us,xx" "us, ua" 2 2 n y 1
grep -qx 'hl.config({ input = { kb_layout = "us,ua" } })' "$C/general.lua" || fail layouts
grep -q 'hl.bind("SUPER + Q", hl.dsp.window.close' "$C/keybinds.lua" || fail end4-close
grep -qx -- '-- mine' "$C/keybinds.lua" || fail "user line lost"
grep -q 'SUN_colored' "$HOME/.config/fastfetch/config.jsonc" && grep -q '"modules": \["os"\]' "$HOME/.config/fastfetch/config.jsonc" || fail logo
grep -q 'wallpaper-theme.py --no-spicetify --no-icons >log' "$HOME/.config/matugen/config.toml" || fail theming

run "" 1 3 n n
! grep -q sunshine-dots "$C/keybinds.lua" || fail "sun preset leaves a block"
grep -q 'logo/sunshineos.txt' "$HOME/.config/fastfetch/config.jsonc" || fail ascii
grep -q 'wallpaper-theme.py --no-btop --no-spicetify --no-icons >log' "$HOME/.config/matugen/config.toml" || fail "theming off"
echo ok
