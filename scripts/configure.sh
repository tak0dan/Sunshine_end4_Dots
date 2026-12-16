#!/usr/bin/env bash
# Sunshine choices on top of the dots: keyboard layouts, call/close keys, autorotation, fastfetch logo, wallpapers, wallpaper colours.
# Only marked blocks in ~/.config/hypr/custom/*.lua (and the logo / theme hook lines) are written; Enter keeps what you have.
# Safe to run again any time: scripts/configure.sh
set -uo pipefail

here=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
config=${XDG_CONFIG_HOME:-$HOME/.config}
custom=$config/hypr/custom
XKB_LST=${XKB_LST:-/usr/share/X11/xkb/rules/evdev.lst}
DMI=${DMI_DIR:-/sys/class/dmi/id}
WALLPAPERS_REPO=https://github.com/tak0dan/sunshineos-wallpapers.git
SUNS=(sol sirius betelgeuse capella polaris canopus eliz eirwen)

ask() { REPLY=; read -rp "$1 " REPLY || REPLY=; REPLY=${REPLY:-${2:-}}; }
helper() { command -v paru || command -v yay; }
need() {   # need COMMAND PACKAGE: install the package with the AUR helper (it also serves the repositories)
    command -v "$1" &>/dev/null && return 0
    local h; h=$(helper) || { echo "No AUR helper (paru/yay): install $2 yourself"; return 1; }
    "$h" -S --needed "$2"
}

# block FILE NAME [LUA]: replace our block NAME in FILE; without LUA only remove it
block() {
    mkdir -p "$(dirname "$1")"; touch "$1"
    sed -i "/^-- >>> sunshine-dots: $2\$/,/^-- <<< sunshine-dots: $2\$/d" "$1"
    [[ -z ${3:-} ]] || printf -- '-- >>> sunshine-dots: %s\n%s\n-- <<< sunshine-dots: %s\n' "$2" "$3" "$2" >> "$1"
}

languages() {
    local l bad
    while :; do
        ask "Keyboard layouts, comma separated, e.g. us,ua [keep]:"
        l=${REPLY// /}
        [[ -n $l ]] || return 0
        bad=
        for x in ${l//,/ }; do
            sed -n '/^! layout/,/^! variant/p' "$XKB_LST" | awk '{print $1}' | grep -qx -- "$x" || bad+=" $x"
        done
        [[ -z $bad ]] && break
        echo "Unknown layout:$bad (see $XKB_LST)"
    done
    block "$custom/general.lua" layouts "hl.config({ input = { kb_layout = \"$l\" } })"
}

keybinds() {
    local call kill lua
    echo "Keys: 1) sun preset: terminal Super+Q, close Super+C   2) end4 preset: terminal Super+Enter, close Super+Q   3) custom"
    ask "Choice [keep]:"
    case $REPLY in
        1) call=q kill=c ;;
        2) call=enter kill=q ;;
        3) ask "Terminal key: Super+Enter or Super+Q? [q]" q; call=${REPLY,,}
           ask "Close key: Super+Q or Super+C? [c]" c; kill=${REPLY,,}
           [[ $call == @(enter|q) && $kill == @(q|c) ]] || { echo "Not one of the choices: keys unchanged"; return 0; }
           [[ $call != "$kill" ]] || { echo "Both on Super+Q: keys unchanged"; return 0; } ;;
        *) return 0 ;;
    esac
    # the dots' own binds are already the sun preset (Super+Enter opens a terminal in every preset)
    if [[ $call == q && $kill == c ]]; then block "$custom/keybinds.lua" keys; return 0; fi
    lua='hl.unbind("SUPER + Q")'$'\n''hl.unbind("SUPER + C")'$'\n'
    lua+="hl.bind(\"SUPER + ${kill^^}\", hl.dsp.window.close(), { description = \"Window: Close\" })"
    [[ $kill != q ]] || lua+=$'\n''hl.bind("SUPER + C", hl.dsp.exec_cmd(codeEditor), { description = "App: Code editor" })'
    block "$custom/keybinds.lua" keys "$lua"
}

autorotate() {
    [[ $(cat "$DMI/sys_vendor" 2>/dev/null) == LENOVO ]] || return 0
    ask "Lenovo detected. Rotate the screen automatically (convertibles such as Yoga)? [y/N]"
    [[ $REPLY == [yY]* ]] || return 0
    local cmd=sunshine-autorotate
    if ! command -v $cmd &>/dev/null; then cmd=iio-hyprland; need $cmd iio-hyprland-git || return 0; fi
    block "$custom/execs.lua" autorotate "hl.on(\"hyprland.start\", function () hl.exec_cmd(\"$cmd\") end)"
}

# set_logo JSON: replace the "logo" object of fastfetch's config
set_logo() {
    python3 - "$config/fastfetch/config.jsonc" "$1" <<'PY'
import re, sys
path, new = sys.argv[1:]
text = open(path).read()
# strings and comments may hold braces: match them as whole tokens
tokens = re.compile(r'"(?:\\.|[^"\\])*"|//[^\n]*|/\*.*?\*/|[{}]', re.S)
start = re.search(r'"logo"\s*:\s*\{', text)
if not start:
    sys.exit("no logo object in " + path)
depth = 0
for t in tokens.finditer(text, start.end() - 1):
    depth += {"{": 1, "}": -1}.get(t[0], 0)
    if depth == 0:
        open(path, "w").write(text[:start.start()] + '"logo": ' + new + text[t.end():])
        break
PY
}

logo() {
    local f=$config/fastfetch/config.jsonc dir=$config/fastfetch/logo sun src
    [[ -f $f ]] || return 0
    echo "Fastfetch logo: 1) current   2) Sun   3) SunshineOS   4) one of the suns"
    ask "Choice [current]:"
    case $REPLY in
        2) set_logo '{ "source": "~/.config/fastfetch/SUN_colored.txt", "type": "file-raw", "width": 46, "padding": { "right": 2 } }' ;;
        3) install -Dm644 "$here/extras/logos/sunshineos.txt" "$dir/sunshineos.txt"
           set_logo '{ "source": "~/.config/fastfetch/logo/sunshineos.txt", "type": "file", "padding": { "right": 2 } }' ;;
        4) local i; for i in "${!SUNS[@]}"; do echo "  $((i + 1))) ${SUNS[i]}"; done
           ask "Which sun? [keep]:"
           [[ $REPLY =~ ^[1-9]$ && -n ${SUNS[REPLY - 1]:-} ]] || return 0
           sun=${SUNS[REPLY - 1]}; src=/usr/share/sunshine/fastfetch/logos/$sun.png
           mkdir -p "$dir"
           cp "$src" "$dir/$sun.png" 2>/dev/null ||
               curl -fsSL "${WALLPAPERS_REPO%.git}/raw/main/eirwen/fastfetch/$sun.png" -o "$dir/$sun.png" || { echo "Could not get the $sun logo"; return 0; }
           need chafa chafa || return 0
           set_logo "{ \"source\": \"~/.config/fastfetch/logo/$sun.png\", \"type\": \"chafa\", \"width\": 46, \"padding\": { \"right\": 2 } }" ;;
    esac
}

wallpapers() {
    local pictures dst
    ask "Install the Sunshine wallpapers (about 450 MB)? [y/N]"
    [[ $REPLY == [yY]* ]] || return 0
    pictures=$(xdg-user-dir PICTURES 2>/dev/null) || pictures=$HOME/Pictures
    dst=$pictures/Wallpapers/sunshineos-wallpapers
    if [[ -d $dst/.git ]]; then git -C "$dst" pull --ff-only; else git clone --depth 1 "$WALLPAPERS_REPO" "$dst"; fi ||
        echo "Wallpapers were not downloaded; run scripts/configure.sh again later"
}

theming() {
    local f=$config/matugen/config.toml flags= pick
    [[ -f $f ]] || return 0
    ask "Colour apps from the wallpaper (wallust)? [Y/n/keep]" keep
    case $REPLY in
        [nN]*) pick= ;;
        [yY]*) echo "  1) btop  2) spotify (installs spicetify)  3) icons"
               ask "Which ones, space separated? [1 2 3]" "1 2 3"; pick=" $REPLY " ;;
        *) return 0 ;;
    esac
    [[ $pick == *" 1 "* ]] || flags+=" --no-btop"
    [[ $pick == *" 2 "* ]] || flags+=" --no-spicetify"
    [[ $pick == *" 3 "* ]] || flags+=" --no-icons"
    sed -i "/wallpaper-theme\.py/{s/ --no-\(btop\|spicetify\|icons\)//g; s/wallpaper-theme\.py/&$flags/}" "$f"
    # services.sh (run after this) sets spicetify up for the Wallpaper theme
    [[ $pick != *" 2 "* ]] || need spicetify spicetify-cli || true
}

taps() {   # native libinput tapping is the default; the daemon is only for a libinput that aborts Hyprland on multi-finger taps
    local v; v=$(pacman -Q libinput 2>/dev/null | awk '{print $2}')
    [[ $v == 1.33.0-* ]] || return 0
    echo "libinput $v can crash Hyprland on multi-finger taps."
    ask "Use the fallback tap daemon instead of native tapping (no double-tap drag)? [y/N/keep]" keep
    case $REPLY in
        [yY]*) block "$custom/general.lua" taps 'hl.config({ input = { touchpad = { tap_to_click = false, tap_and_drag = false } } })' ;;
        [nN]*) block "$custom/general.lua" taps ;;
    esac
}

languages
taps
keybinds
autorotate
logo
wallpapers
theming
command -v hyprctl &>/dev/null && [[ -n ${HYPRLAND_INSTANCE_SIGNATURE:-} ]] && hyprctl reload >/dev/null
exit 0
