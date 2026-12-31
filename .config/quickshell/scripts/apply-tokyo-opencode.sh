#!/bin/sh
# Point OpenCode's TUI at the Tokyo theme for "night" or "day".
#
# Run by Theme.applyKdeMode() alongside plasma-apply-colorscheme and
# apply-tokyo-gtk.sh. The TUI watches cli.json and reloads on edit, so
# a running opencode in kitty flips with the bar toggle.
#
# Night uses the built-in "tokyonight" theme (the original Folke
# TokyoNight dark palette shipped with OpenCode). Day uses the custom
# "tokyo" theme in ~/.config/opencode/themes/tokyo.json, whose light
# section carries the darkened Tokyo Day palette matched to the bar.

mode="$1"
case "$mode" in
    night) omode="dark";  oname="tokyonight" ;;
    day)   omode="light"; oname="tokyo" ;;
    *) echo "usage: $0 night|day" >&2; exit 1 ;;
esac

python3 - "$HOME/.config/opencode/cli.json" "$omode" "$oname" <<'EOF'
import json, sys
path, omode, oname = sys.argv[1], sys.argv[2], sys.argv[3]
try:
    data = json.load(open(path))
except (OSError, ValueError):
    data = {"$schema": "https://opencode.ai/v2/cli.json"}
data.setdefault("theme", {})["name"] = oname
data["theme"]["mode"] = omode
with open(path, "w") as f:
    json.dump(data, f, indent=2)
    f.write("\n")
EOF
