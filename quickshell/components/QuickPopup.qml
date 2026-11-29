import Quickshell
import QtQuick
import Quickshell.Hyprland

PopupWindow {
    id: root
    // Set this to show or hide the popup. `visible` follows it and stays true
    // until the closing animation has finished.
    property bool open: false
    property bool closeOnUnfocus: true
    property int padding: 8
    default property alias contents: column.data
    // The item the popup opens under, centred on it. An Indicator sets this on its popup.
    property Item anchorItem: null

    anchor.item: anchorItem
    anchor.rect.y: anchorItem?.height ?? 0
    anchor.rect.x: ((anchorItem?.width ?? 0) - implicitWidth) / 2

    visible: open || content.opacity > 0
    color: "transparent"
    implicitWidth: column.implicitWidth + 2 * padding
    implicitHeight: column.implicitHeight + 2 * padding

    // Only one popup open at a time: the last one opened wins.
    onOpenChanged: {
        if (open) {
            PopupManager.current = root
            content.forceActiveFocus()  // so that Esc works without clicking inside first
        }
    }
    Connections {
        target: PopupManager
        function onCurrentChanged() {
            if (PopupManager.current !== root)
                root.open = false
        }
    }

    HyprlandFocusGrab {
        // The bar is whitelisted too, so a click on another indicator reaches it
        // instead of only ending the grab.
        windows: [root, root.parentWindow]
        // Released as soon as the popup starts closing, so focus returns without waiting for the fade.
        active: root.closeOnUnfocus && root.open && root.backingWindowVisible
        onCleared: root.open = false
    }

    Rectangle {
        id: content
        focus: true
        // Keys travel up from the focused item, so a child (the password field) can take Esc first.
        Keys.onEscapePressed: PopupManager.dismiss()
        width: root.implicitWidth
        height: root.implicitHeight
        radius: 10
        opacity: root.open ? 1 : 0
        scale: root.open ? 1 : 0.6  // grows out of its top edge, which is next to the bar
        transformOrigin: Item.Top
        Behavior on opacity { NumberAnimation { duration: 100; easing.type: Easing.OutCubic } }
        Behavior on scale { NumberAnimation { duration: 100; easing.type: Easing.OutCubic } }
        color: Theme.surface

        Column {
            id: column
            anchors { fill: parent; margins: root.padding}
        }
    }
}
