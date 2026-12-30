#!/usr/bin/env bash
# The layout binds must match keycodes: with Shift held, Left Alt reports as
# Meta_L, so a bind on the Alt_L keysym never fires.
p=$(dirname "${BASH_SOURCE[0]}")/../patch/dots-hyprland.patch
fail() { echo "FAIL: $1" >&2; exit 1; }
grep -qF '+hl.bind("SHIFT + ALT + code:64",' "$p" || fail "per-window bind"
grep -qF '+hl.bind("ALT + SHIFT + code:50",' "$p" || fail "global bind"
echo ok
