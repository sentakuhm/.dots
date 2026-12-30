import QtQuick
import Quickshell
import Quickshell.Io
import Sentaku.State
import qs.services
import qs.utils

// Re-applies the animation choice saved by Mando's Hypr Settings page
// (Paths.state/hypr-animations, "true"/"false") after a reboot or a
// Hyprland config reload, both of which reset animations:enabled to
// whatever hyprland.lua declares. No saved choice -> leave Hyprland's
// config alone. Game mode overrides this (it forces animations off).
Scope {
    id: root

    // -1 = no saved choice yet, 0 = animations off, 1 = animations on
    property int savedAnimations: -1

    function applySaved(): void {
        if (savedAnimations < 0 || RuntimeState.gameMode)
            return;
        animsWriter.command = ["hyprctl", "eval", `hl.config({ animations = { enabled = ${savedAnimations === 1} } })`];
        animsWriter.running = true;
    }

    FileView {
        id: stateFile

        path: `${Paths.state}/hypr-animations`
        printErrors: false
        onLoaded: {
            const value = text().trim();
            if (value === "true") {
                root.savedAnimations = 1;
                root.applySaved();
            } else if (value === "false") {
                root.savedAnimations = 0;
                root.applySaved();
            }
        }
        onLoadFailed: {}
    }

    Process {
        id: animsWriter
    }

    Connections {
        function onConfigReloaded(): void {
            root.applySaved();
        }

        target: Hypr
    }
}
