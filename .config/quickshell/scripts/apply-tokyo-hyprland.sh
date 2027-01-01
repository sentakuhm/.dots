#!/bin/sh
# Apply the Tokyo window colours for "night" or "day" to a running Hyprland.
#
# Run by Theme.applyKdeMode() on every Day/Night toggle, after
# plasma-apply-colorscheme / apply-tokyo-gtk.sh / apply-tokyo-opencode.sh.
# hyprctl eval applies hl.config() live, so borders and shadows repaint
# without a config reload. modules/animations.lua reads the same palette
# from ~/.local/state/sentaku/theme.json, so a later `hyprctl reload`
# (or fresh login) keeps the mode instead of reverting to the old
# hardcoded green gradient.
#
# Colours mirror Theme.qml: night accent #7aa2f7 -> purple #bb9af7,
# day accent #2f6bd6 -> purple #6a4fd6; inactive borders use the muted
# text colour at 0.67 alpha; shadows use the background colour.

mode="$1"
case "$mode" in
    night) ;;
    day)   ;;
    *) echo "usage: $0 night|day" >&2; exit 1 ;;
esac

# No compositor (e.g. a headless shell start) is not an error: the
# Lua config picks the palette up from theme.json on the next load.
command -v hyprctl >/dev/null 2>&1 || exit 0

if [ "$mode" = night ]; then
    hyprctl eval 'hl.config({ general = { col = { active_border = { colors = { "rgba(7aa2f7ee)", "rgba(bb9af7ee)" }, angle = 45 }, inactive_border = "rgba(828bb8aa)" } }, decoration = { shadow = { color = 0xee1a1a1a } } })' >/dev/null 2>&1 || true
else
    hyprctl eval 'hl.config({ general = { col = { active_border = { colors = { "rgba(2f6bd6ee)", "rgba(6a4fd6ee)" }, angle = 45 }, inactive_border = "rgba(5f6a8aaa)" } }, decoration = { shadow = { color = 0xaa34385a } } })' >/dev/null 2>&1 || true
fi
exit 0
