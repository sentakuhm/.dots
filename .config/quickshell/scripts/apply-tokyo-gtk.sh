#!/bin/sh
# Apply the Tokyo GTK flavour for "night" or "day".
#
# Run by Theme.applyKdeMode() immediately after plasma-apply-colorscheme,
# which rewrites kdeglobals, gtk-2.0/gtkrc, gtk-3.0/gtk-4.0 settings.ini
# and both colors.css files from Tokyo{Day,Night}.colors. This script
# finishes the job:
#
#   * GTK 2: point gtk-theme-name at ~/.local/share/themes/Tokyo{Day,Night}/gtk-2.0
#     (Breeze's widgets, Tokyo gtk-color-scheme) instead of Breeze(-Dark),
#     whose gtkrc colours are hardcoded blue/grey.
#   * GTK 3/4: Breeze's gtk.css is fully @define-color *_breeze-driven
#     and plasma's colors.css already carries the Tokyo values, except
#     for two hardcoded hexes (notebook header hover #da4453 and a
#     sidebar separator mix()). Rewrite the user gtk.css to override
#     those two spots with the mode's Tokyo error / fg+bg mix.
#
# plasma-apply-colorscheme never touches gtk-3.0/gtk.css or
# gtk-4.0/gtk.css, so rewriting them here is safe.

mode="$1"
case "$mode" in
    night) theme="TokyoNight" ;;
    day)   theme="TokyoDay" ;;
    *) echo "usage: $0 night|day" >&2; exit 1 ;;
esac

# --- GTK 2: switch theme name, preserving every other gtkrc line ---
gtkrc="$HOME/.config/gtk-2.0/gtkrc"
if [ -f "$gtkrc" ]; then
    if grep -q '^gtk-theme-name=' "$gtkrc"; then
        sed -i "s|^gtk-theme-name=.*|gtk-theme-name=\"$theme\"|" "$gtkrc"
    else
        printf 'gtk-theme-name="%s"\n' "$theme" >> "$gtkrc"
    fi
fi

# --- GTK 3/4: Tokyo overrides for the two hardcoded Breeze hexes ---
if [ "$mode" = night ]; then
    error="#f7768e"   # ForegroundNegative
    mix="mix(#c0caf5,#1a1b26,0.1)"
else
    error="#c94f6d"   # ForegroundNegative
    mix="mix(#34385a,#cfd1d8,0.1)"
fi

# --- Re-assert the system colour preference directly ---
# plasma-apply-colorscheme propagates the scheme to dconf
# (org.gnome.desktop.interface/color-scheme) and to settings.ini's
# gtk-application-prefer-dark-theme via D-Bus, and that propagation is
# lost when kded6 is not yet running (first toggle after a reboot) --
# worse, plasma then early-exits "already set" on every later toggle, so
# dconf/portal stay stale forever and kitty never follows. Writing dconf
# and settings.ini ourselves is idempotent and daemon-free, so do it
# unconditionally: the GTK portal backend (hyprland;gtk) reads dconf and
# emits SettingChanged, which is what kitty's auto-theme listens to.
if [ "$mode" = night ]; then
    gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark' 2>/dev/null
    dark=true
else
    gsettings set org.gnome.desktop.interface color-scheme 'prefer-light' 2>/dev/null
    dark=false
fi
for gtk in gtk-3.0 gtk-4.0; do
    ini="$HOME/.config/$gtk/settings.ini"
    if [ -f "$ini" ] && grep -q '^gtk-application-prefer-dark-theme=' "$ini"; then
        sed -i "s|^gtk-application-prefer-dark-theme=.*|gtk-application-prefer-dark-theme=$dark|" "$ini"
    fi
done

# --- LACT: keep it on generic Adwaita so it follows the system
# color-scheme live. theme: automatic / breeze injects a static
# Breeze dark/light CSS at startup and never re-reads the preference,
# so a running instance stays in the old mode. LACT's Preferences
# rewrites ui.yaml, so re-assert adwaita on every toggle. ---
if [ -f "$HOME/.config/lact/ui.yaml" ]; then
    sed -i 's/^theme:.*/theme: adwaita/' "$HOME/.config/lact/ui.yaml"
fi

for gtk in gtk-3.0 gtk-4.0; do
    cat > "$HOME/.config/$gtk/gtk.css" <<EOF
@import 'colors.css';
/* Tokyo override (apply-tokyo-gtk.sh): Breeze's gtk.css hardcodes
   these two colours instead of using @define-color *_breeze. */
notebook > header button.flat:active, notebook > header button.flat:hover {
  color: $error; }
.sidebar .sidebar-header > separator {
  background-color: $mix; }
EOF
done
