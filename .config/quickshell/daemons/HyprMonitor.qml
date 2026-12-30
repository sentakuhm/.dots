import QtQuick
import Quickshell
import Quickshell.Io
import qs.services
import qs.utils

// Re-applies the monitor mode/scale saved by Mando's Hypr Settings page
// (Paths.state/hypr-monitor, JSON: {output, width, height, refresh, scale})
// after a reboot or a Hyprland config reload, both of which reset the
// monitor to whatever hyprland.lua declares. No saved choice -> leave
// Hyprland's config alone.
Scope {
    id: root

    property var savedMonitor: null

    function applySaved(): void {
        if (!savedMonitor || !savedMonitor.output || !savedMonitor.width || !savedMonitor.height || !savedMonitor.refresh || !savedMonitor.scale)
            return;
        monitorWriter.command = ["hyprctl", "eval", `hl.monitor({ output = "${savedMonitor.output}", mode = "${savedMonitor.width}x${savedMonitor.height}@${savedMonitor.refresh}", scale = ${savedMonitor.scale} })`];
        monitorWriter.running = true;
    }

    FileView {
        id: stateFile

        path: `${Paths.state}/hypr-monitor`
        printErrors: false
        onLoaded: {
            try {
                const data = JSON.parse(text());
                if (data && data.output) {
                    root.savedMonitor = data;
                    root.applySaved();
                }
            } catch (e) {
                console.warn("HyprMonitor: failed to parse saved monitor state:", text);
            }
        }
        onLoadFailed: {}
    }

    Process {
        id: monitorWriter
    }

    Connections {
        function onConfigReloaded(): void {
            root.applySaved();
        }

        target: Hypr
    }
}
