Indicator {
    id: root

    icon: notificationpanel.modeIcon
    text: NotificationStore.unreadCount

    popup: QuickPopup {
        id: popup
        NotificationPanel {
            id: notificationpanel
        }
    }
}
