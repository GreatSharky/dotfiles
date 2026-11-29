// AppIcon.qml
// A clickable icon that grows and shrinks smoothly.
//   source   icon path or file URL (anything IconImage accepts)
//   size     icon size in pixels, changes are animated
//   enabled  inherited: a disabled icon is dimmed and ignores clicks
//   clicked  inherited signal from the mouse area, use onClicked
//   hovered  true while the mouse is over the icon
//   badge    shows a small dot in the bottom right corner
import QtQuick
import Quickshell.Widgets

WrapperMouseArea {
    id: root

    property string source
    property bool badge: false
    property real size: 22
    property real oppacity: 1
    readonly property bool hovered: containsMouse

    hoverEnabled: true
    cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor

    IconImage {
        implicitSize: root.size
        source: root.source
        opacity: root.opacity

        Behavior on implicitSize {
            NumberAnimation { duration: 200; easing.type: Easing.OutCubic }
        }
        Behavior on opacity {
            NumberAnimation { duration: 120 }
        }

        // The badge dot. It lives inside the image, because the wrapper takes only one child.
        Rectangle {
            visible: root.badge
            width: 8
            height: 8
            radius: 4
            color: Theme.accent
            border.width: 1
            border.color: Theme.muted
            anchors { bottom: parent.bottom; right: parent.right }
        }
    }
}
