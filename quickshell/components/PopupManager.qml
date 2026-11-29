// PopupManager.qml
// Keeps track of the popup that was opened last, so only one popup is open at a time.
// Each QuickPopup registers itself here when it opens and closes itself when another one does.
pragma Singleton

import Quickshell
import Quickshell.Hyprland

Singleton {
  id: manager

  property var current: null

  // The window that had focus last. Kept here because Hyprland may report no active window
  // while the bar or a popup has the keyboard.
  property HyprlandToplevel lastWindow: null
  readonly property HyprlandToplevel activeWindow: Hyprland.activeToplevel
  onActiveWindowChanged: if (activeWindow) lastWindow = activeWindow

  // Close the open popup from the keyboard and give the focus back to the window.
  // Hyprland does not do that by itself until the mouse moves.
  function dismiss() {
    if (!current?.open)
      return
    current.open = false
    // Later, so that the focus grab is released first.
    Qt.callLater(manager.focusLastWindow)
  }

  function focusLastWindow() {
    // Never switch workspaces, e.g. when the popup was opened on an empty one.
    if (lastWindow && lastWindow.workspace === Hyprland.focusedWorkspace)
      Hyprland.dispatch(`hl.dsp.focus({ window = "address:0x${lastWindow.address}" })`)
  }
}
