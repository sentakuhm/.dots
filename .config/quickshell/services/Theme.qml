pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.services
import qs.utils

// Bar / popup / frame palette. Two variants of the same Tokyo palette:
// "night" (the original TokyoNight Night) and "day" (Tokyo Day, the light
// counterpart). Every colour below is a binding on `isDay`, so flipping
// `mode` repaints the bar, popups and frame live, with no restart.
//
// The dashboard, quick menu and Mando do not read this file: they use the
// Material-3 palette in services/Colours.qml, loaded from
// ~/.local/state/sentaku/scheme.json. setMode() swaps that file too
// (sentaku/scheme.json <-> sentaku/scheme-day.json), so both halves of the
// shell change together. It also applies the matching KDE colour scheme
// (TokyoNight / TokyoDay) via plasma-apply-colorscheme, so Qt/KDE apps
// follow the same switch. The choice is persisted in
// ~/.local/state/sentaku/theme.json and restored on every shell start.
Singleton {
    id: root

    // "night" or "day". Night is the default (and the fallback when the
    // saved file is missing or holds an unknown value).
    property string mode: "night"
    readonly property bool isDay: mode === "day"
    readonly property bool isNight: mode === "night"

    // Backgrounds keep the same 70% alpha (B3) in both variants, so the
    // glass effect over the wallpaper is unchanged; only the RGB shifts.
    property color bg: isDay ? "#B3cfd1d8" : "#B31a1b26"               // main background
    property color surface: isDay ? "#B3c2c6d1" : "#B316161e"           // darker surface
    property color surfaceRaised: isDay ? "#B3d6d8de" : "#B31f2335"     // raised / card surface
    property color popupBg: isDay ? "#B3d5d8de" : "#B320263a"          // popup glass, lifted tint
    property color popupBorder: isDay ? "#996e779c" : "#9939435f"      // subtle popup/search outline
    property color border: isDay ? "#996e779c" : "#993b4261"           // translucent subtle borders
    property color text: isDay ? "#34385a" : "#c0caf5"                 // main foreground
    property color muted: isDay ? "#5f6a8a" : "#828BB8"                // comments / muted text
    property color accent: isDay ? "#2f6bd6" : "#7aa2f7"              // blue accent
    // Soft accent: a filled surface for focused/hovered controls, and the
    // border of hovered pills. Night is a dark blue fill with light text;
    // day is a light blue tint with dark text (same accent, opposite pole).
    property color accentSoft: isDay ? "#b5c2dd" : "#3d59a1"
    property color accentActive: isDay ? "#c7cfe1" : "#2b3a57"        // faint highlight bg, active workspaces
    property color accentActiveText: isDay ? "#2f6bd6" : "#93b3ec"    // active workspace number/icon
    property color activity: isDay ? "#6a4fd6" : "#bb9af7"            // purple: window opened elsewhere
    property color activitySoft: isDay ? "#cbc3e1" : "#705c94"        // soft fill for those workspace cells
    property color lavender: isDay ? "#6a4fd6" : "#bb9af7"            // purple / magenta
    property color green: isDay ? "#2f7d4f" : "#9ece6a"
    property color yellow: isDay ? "#9a6b1f" : "#e0af68"
    property color red: isDay ? "#c94f6d" : "#f7768e"
    property color cyan: isDay ? "#0b7fa8" : "#22d3ee"                // Arch logo glyph

    property string iconFont: "Symbols Nerd Font"
    property string uiFont: "Google Sans Flex"
    // Clock + workspace numerals use Rubik (matches the Sentaku plugin's
    // appearance.font.clock / .workspaces defaults). JetBrainsMono Nerd Font is
    // reserved for mono/terminal-ish text (see sentaku/shell.json "mono").
    property string clockFont: "Rubik"

    // Apply the matching KDE colour scheme. Qt/KDE apps run with
    // QT_QPA_PLATFORMTHEME=kde (hypr/modules/env.lua), so they read
    // ~/.config/kdeglobals, not hyprqt6engine.conf (unused under that env
    // var). plasma-apply-colorscheme rewrites kdeglobals from
    // ~/.local/share/color-schemes/Tokyo{Day,Night}.colors and notifies
    // running KDE apps. GTK apps (Firefox, Discord) do not use kdeglobals.
    function applyKdeMode(newMode: string): void {
        // plasma-apply-colorscheme rewrites kdeglobals + GTK settings.ini /
        // colors.css from the Tokyo scheme; the GTK script then switches
        // GTK 2 to ~/.local/share/themes/Tokyo{Day,Night} and patches the two
        // hardcoded Breeze hexes in the GTK 3/4 user gtk.css; the OpenCode
        // script flips cli.json, and the Hyprland script repaints window
        // borders/shadows live via hyprctl eval (modules/animations.lua
        // re-reads theme.json on reload). Run them in one sh so the scripts
        // always see plasma's fresh files.
        const scheme = newMode === "day" ? "TokyoDay" : "TokyoNight"
        Quickshell.execDetached(["sh", "-c",
            `plasma-apply-colorscheme ${scheme} && "$HOME/.config/quickshell/scripts/apply-tokyo-gtk.sh" ${newMode} && "$HOME/.config/quickshell/scripts/apply-tokyo-opencode.sh" ${newMode} && "$HOME/.config/quickshell/scripts/apply-tokyo-hyprland.sh" ${newMode}`])
    }

    function setMode(newMode: string): void {
        if (newMode !== "night" && newMode !== "day")
            return
        if (root.mode === newMode)
            return
        root.mode = newMode
        modeFile.setText(JSON.stringify({ mode: newMode }))
        // Keep the dashboard / quick menu / Mando palette in step.
        Colours.applyTokyoMode(newMode)
        // Keep Qt/KDE apps in step.
        applyKdeMode(newMode)
    }

    function toggle(): void {
        setMode(isDay ? "night" : "day")
    }

    FileView {
        id: modeFile

        path: `${Paths.state}/theme.json`
        printErrors: false
        onLoaded: {
            try {
                const saved = JSON.parse(text())
                if (saved && (saved.mode === "night" || saved.mode === "day")) {
                    root.mode = saved.mode
                    // Re-apply the dashboard and KDE schemes too: a fresh
                    // login would otherwise keep whatever scheme.json /
                    // kdeglobals was last left at, not the saved mode.
                    Colours.applyTokyoMode(saved.mode)
                    applyKdeMode(saved.mode)
                }
            } catch (error) {
                console.warn("Theme: could not parse saved theme:", error)
            }
        }
        onLoadFailed: {}
    }
}
