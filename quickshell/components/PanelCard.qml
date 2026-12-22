import QtQuick
import QtQuick.Layouts

Rectangle {
    id: root
    required property var record
    property alias actions: actionRow.data

    property var settings: NotificationStore.settings
    property var appSettings: NotificationStore.settings.apps[record.key] ?? NotificationStore.quietDefaults
    property var soundIcon: appSettings.sound ? "󰂞" : "󱏧"
    property var toastIcon: appSettings.toast ? "" : "󰳯"
    property var panelIcon: appSettings.panel ? "󰂚" : "󰂛"
    property var indicatorIcon: appSettings.indicator ? "" : ""

    implicitHeight: card.implicitHeight + 2 * border.width
    radius: 10
    color: Theme.bgDark
    border.width: 1
    border.color: Theme.border

    function toggle(flag) {
        NotificationStore.setAppFlag(record.key, flag, !appSettings[flag]);
    }

    NotificationCard {
        id: card
        anchors.fill: parent
        anchors.margins: root.border.width
        record: root.record
        color: "transparent"
        border.width: 0
        headerInset: actionRow.width
    }

    // Declared after the card, so it is on top and takes its own clicks.
    RowLayout {
        id: actionRow
        anchors {
            top: parent.top
            right: parent.right
            margins: 6
        }
        spacing: 4

        CardButton {
            text: root.soundIcon
            onClicked: root.toggle("sound")
        }

        CardButton {
            text: root.toastIcon
            onClicked: root.toggle("toast")
        }

        CardButton {
            text: root.panelIcon
            //onClicked: root.toggle("panel")
        }

        CardButton {
            text: root.indicatorIcon
            onClicked: root.toggle("indicator")
        }

        CardButton {
            text: ""
            onClicked: NotificationStore.dismiss(root.record.id)
        }
    }
}
