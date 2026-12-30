import QtQuick
import Quickshell
import Sentaku.State
import qs.daemons

// Background behaviour behind the quick menu. Created ONCE (on the primary screen) by
// components/UtilitiesSlot.qml, never per screen:
//   - Keep awake  -> daemons/IdleInhibit.qml (Wayland idle inhibitor + `qs ipc` target idleInhibitor)
//   - Game mode   -> daemons/GameMode.qml   (applies/restores Hyprland options + target gameMode)
//   - Animations  -> daemons/HyprAnimations.qml (re-applies the saved Hypr Settings choice at start / on config reload)
//   - Monitor     -> daemons/HyprMonitor.qml    (re-applies the saved refresh rate/scale at start / on config reload)
//   - Do not disturb: the quick toggle follows, and drives, your NotifStore's `dnd`.
Scope {
    id: root

    // Senta's NotifStore (has a bool `dnd`).
    required property var notifs

    IdleInhibit {}
    GameMode {}
    HyprAnimations {}
    HyprMonitor {}

    // NOTE: No FontLoader here on purpose — see DashboardHost.qml. Loading the
    // bundled Google Sans Flex alongside the system-installed one creates a
    // duplicate family name that corrupts scene-graph glyph rendering.

    // Senta's own state is the source of truth at startup: PersistentState survives
    // restarts, and a forgotten "do not disturb" after a reboot would silently hide notifications.
    Component.onCompleted: PersistentState.doNotDisturb = root.notifs.dnd

    Connections {
        function onDoNotDisturbChanged(): void {
            if (root.notifs.dnd !== PersistentState.doNotDisturb)
                root.notifs.dnd = PersistentState.doNotDisturb;
        }

        target: PersistentState
    }

    Connections {
        function onDndChanged(): void {
            if (PersistentState.doNotDisturb !== root.notifs.dnd)
                PersistentState.doNotDisturb = root.notifs.dnd;
        }

        target: root.notifs
    }
}
