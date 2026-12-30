pragma Singleton

import QtQuick
import Quickshell

// Shared access to the QsWindow that owns an Item.
//
// QsWindow itself is uncreatable (PanelWindow / PopupWindow / FloatingWindow
// are the concrete types), but every window inherits its common behaviour:
// visible, implicitWidth/implicitHeight, mask, color, screen,
// devicePixelRatio, contentItem, and the itemPosition / itemRect /
// mapFromItem helpers. The attached property QsWindow.window is only
// available on Items inside a window, so these helpers take the Item whose
// window is wanted and resolve it there. Use them instead of reaching for
// QsWindow.window directly, so the fallback behaviour lives in one place.
//
// Note: QsWindow.window is null until the window is connected; bindings
// using these helpers re-evaluate once it becomes available.
Singleton {
    id: root

    // The owning QsWindow for `item` (null before windowConnected).
    function windowFor(item: Item): QsWindow {
        return item.QsWindow.window
    }

    // Device pixel ratio of the owning window, falling back to 1 when
    // the window is not connected yet.
    function devicePixelRatioFor(item: Item): real {
        return (item.QsWindow.window as QsWindow)?.devicePixelRatio ?? 1
    }

    // The window's content item, or null before windowConnected.
    function contentItemFor(item: Item): Item {
        const win = item.QsWindow.window
        return win?.contentItem ?? null
    }

    // The item popups/menus should be parented to inside this window:
    // the window's `interactionWrapper` when it exposes one (Senta's
    // DashboardHost / UtilitiesHost), otherwise the window's content item.
    // Returns null before windowConnected.
    function hostItemFor(item: Item): Item {
        const win = item.QsWindow.window
        return win?.interactionWrapper ?? win?.contentItem ?? null
    }

    // Whether the owning window is visible (false before windowConnected).
    function visibleFor(item: Item): bool {
        const win = item.QsWindow.window as QsWindow
        return win ? win.visible : false
    }
}
