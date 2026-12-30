pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import Sentaku.Config
import Sentaku.I18n
import qs.components.controls
import qs.modules.mando.common
import qs.utils

PageBase {
    id: root

    title: Tr.tr("Hypr Settings")

    // Live value of Hyprland's animation master switch (animations:enabled).
    // Read from the compositor, not from shell config, so it stays truthful
    // even when animations are toggled elsewhere (game mode, hyprctl, reload).
    property bool animationsEnabled: true

    // Primary monitor, read live from `hyprctl -j monitors`.
    property string monitorName: ""
    property int monitorWidth: 0
    property int monitorHeight: 0
    property int monitorRefresh: 0
    property var monitorScale: 0
    property int highestRefresh: 0
    property var availableScales: []
    property var availableModes: []

    // Refresh rates offered, ordered to match the menu. -1 = scan the
    // monitor's modes at its current resolution and pick the highest.
    readonly property list<MenuItem> refreshItems: [
        MenuItem {
            text: "60 Hz"
            value: 60
        },
        MenuItem {
            text: "144 Hz"
            value: 144
        },
        MenuItem {
            text: "180 Hz"
            value: 180
        },
        MenuItem {
            text: Tr.tr("Highest available")
            value: -1
        }
    ]

    // Scale factors offered, as percentages.
    readonly property list<MenuItem> scaleItems: [
        MenuItem {
            text: "100%"
            value: 1
        },
        MenuItem {
            text: "125%"
            value: 1.25
        },
        MenuItem {
            text: "150%"
            value: 1.6
        },
        MenuItem {
            text: "200%"
            value: 2
        }
    ]

    function applyMonitor(name: string, width: int, height: int, refresh: int, scale: var): void {
        if (!name || width <= 0 || height <= 0 || refresh <= 0 || scale <= 0)
            return;
        monitorStateFile.setText(JSON.stringify({
            output: name,
            width: width,
            height: height,
            refresh: refresh,
            scale: scale
        }));
        monitorWriter.command = ["hyprctl", "eval", `hl.monitor({ output = "${name}", mode = "${width}x${height}@${refresh}", scale = ${scale} })`];
        monitorWriter.running = true;
    }

    function setRefreshRate(rate: int): void {
        if (!monitorName)
            return;
        if (rate === -1)
            rate = highestRefresh;
        if (rate <= 0) {
            console.warn("HyprSettings: no highest available refresh rate found for", monitorName);
            return;
        }
        applyMonitor(monitorName, monitorWidth, monitorHeight, rate, monitorScale);
    }

    function setScale(scale: var): void {
        if (!monitorName || scale <= 0)
            return;
        if (availableScales.length > 0 && !availableScales.some(s => Math.abs(s - scale) < 0.001)) {
            console.warn("HyprSettings: scale", scale, "not available on", monitorName);
            return;
        }
        applyMonitor(monitorName, monitorWidth, monitorHeight, monitorRefresh, scale);
    }

    // Hyprland 0.57 uses the Lua config, so runtime changes go through
    // `hl.config`. The choice is also written to a state file
    // (Paths.state/hypr-animations), so daemons/HyprAnimations.qml can
    // re-apply it after a reboot or a config reload, which would otherwise
    // restore whatever hyprland.lua declares.
    function setAnimationsEnabled(enabled: bool): void {
        stateFile.setText(enabled ? "true" : "false");
        animsWriter.command = ["hyprctl", "eval", `hl.config({ animations = { enabled = ${enabled} } })`];
        animsWriter.running = true;
    }

    Component.onCompleted: {
        animsReader.running = true;
        monitorReader.running = true;
    }

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        spacing: Tokens.spacing.extraSmall / 2

        // Reads the live animations:enabled state from Hyprland
        Process {
            id: animsReader

            command: ["hyprctl", "-j", "getoption", "animations:enabled"]

            stdout: StdioCollector {
                onStreamFinished: {
                    try {
                        const enabled = JSON.parse(text).bool === true;
                        root.animationsEnabled = enabled;
                        // Re-bind: user interaction breaks the checked binding
                        animToggle.checked = Qt.binding(() => root.animationsEnabled);
                    } catch (e) {
                        console.warn("HyprSettings: failed to read animations:enabled:", text);
                    }
                }
            }
        }

        // Applies the toggle to the running compositor
        Process {
            id: animsWriter

            stdout: StdioCollector {
                onStreamFinished: animsReader.running = true
            }
        }

        // Persists the choice across reboots; daemons/HyprAnimations.qml
        // re-applies it at shell start and after a config reload.
        FileView {
            id: stateFile

            path: `${Paths.state}/hypr-animations`
            printErrors: false
        }

        // Reads the primary monitor's live mode, scale and available modes
        Process {
            id: monitorReader

            command: ["hyprctl", "-j", "monitors"]

            stdout: StdioCollector {
                onStreamFinished: {
                    try {
                        const monitors = JSON.parse(text);
                        const m = monitors.find(m => !m.disabled) ?? monitors[0];
                        if (!m)
                            return;
                        root.monitorName = m.name;
                        root.monitorWidth = m.width;
                        root.monitorHeight = m.height;
                        root.monitorRefresh = Math.round(m.refreshRate);
                        root.monitorScale = m.scale;
                        root.availableScales = m.availableScales ?? [];
                        root.availableModes = m.availableModes ?? [];
                        let highest = 0;
                        for (const mode of root.availableModes) {
                            const match = /^(\d+)x(\d+)@([\d.]+)Hz$/.exec(mode);
                            if (match && +match[1] === root.monitorWidth && +match[2] === root.monitorHeight)
                                highest = Math.max(highest, parseFloat(match[3]));
                        }
                        root.highestRefresh = Math.round(highest);
                    } catch (e) {
                        console.warn("HyprSettings: failed to read monitors:", text);
                    }
                }
            }
        }

        // Applies a monitor mode/scale to the running compositor
        Process {
            id: monitorWriter

            stdout: StdioCollector {
                onStreamFinished: monitorReader.running = true
            }
        }

        // Persists the monitor choice across reboots; daemons/HyprMonitor.qml
        // re-applies it at shell start and after a config reload.
        FileView {
            id: monitorStateFile

            path: `${Paths.state}/hypr-monitor`
            printErrors: false
        }

        // Animations
        SectionHeader {
            first: true
            text: Tr.tr("Animations")
        }

        ToggleRow {
            id: animToggle

            first: true
            last: true
            text: Tr.tr("Enable animations")
            // TRANSLATORS: the kinds of compositor animations Hyprland runs
            subtext: Tr.tr("Window, workspace and layer animations")
            checked: root.animationsEnabled
            onToggled: root.setAnimationsEnabled(checked)
        }

        // Monitor
        SectionHeader {
            text: Tr.tr("Monitor")
        }

        SelectRow {
            first: true
            label: Tr.tr("Refresh rate")
            subtext: root.monitorName ? Tr.tr("Primary monitor: %1 • %2x%3").arg(root.monitorName).arg(root.monitorWidth).arg(root.monitorHeight) : Tr.tr("No monitor detected")
            menuItems: root.refreshItems
            active: root.refreshItems.find(i => i.value === root.monitorRefresh || (i.value === -1 && root.monitorRefresh === root.highestRefresh)) ?? null
            onSelected: item => root.setRefreshRate(item.value)
        }

        SelectRow {
            last: true
            label: Tr.tr("Scale")
            subtext: Tr.tr("Display scale for the primary monitor")
            menuItems: root.scaleItems
            active: root.scaleItems.find(i => Math.abs(i.value - root.monitorScale) < 0.001) ?? null
            onSelected: item => root.setScale(item.value)
        }
    }
}