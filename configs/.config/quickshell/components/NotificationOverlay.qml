import QtQuick
import Quickshell
import Quickshell.Services.Notifications
import Quickshell.Wayland
import ".."

Item {
    id: root

    property var toastIds: []

    NotificationServer {
        id: server
        keepOnReload: true
        bodySupported: true
        bodyMarkupSupported: false
        actionsSupported: true
        imageSupported: true
        persistenceSupported: true

        onNotification: (notif) => {
            notif.tracked = true
            ShellState.unreadNotifications = server.trackedNotifications.values.length
            if (!ShellState.dnd && ShellState.activePanel !== "notifications") {
                const next = root.toastIds.slice()
                next.unshift(notif.id)
                root.toastIds = next.slice(0, 5)
            }
        }
    }

    function removeToast(id) {
        root.toastIds = root.toastIds.filter(tid => tid !== id)
    }

    function dismissNotif(notif) {
        removeToast(notif.id)
        notif.dismiss()
        ShellState.unreadNotifications = server.trackedNotifications.values.length
    }

    function clearAll() {
        const list = Array.from(server.trackedNotifications.values)
        for (const n of list) {
            n.dismiss()
        }
        root.toastIds = []
        ShellState.unreadNotifications = 0
    }

    Connections {
        target: server.trackedNotifications
        function onValuesChanged() {
            ShellState.unreadNotifications = server.trackedNotifications.values.length
        }
    }

    readonly property var activeToasts: {
        const map = {}
        const all = server.trackedNotifications.values
        for (let i = 0; i < all.length; i++) {
            map[all[i].id] = all[i]
        }
        const out = []
        for (let j = 0; j < root.toastIds.length; j++) {
            const n = map[root.toastIds[j]]
            if (n) out.push(n)
        }
        return out
    }

    // Floating Toasts (top-right)
    PanelWindow {
        visible: root.activeToasts.length > 0 && ShellState.activePanel !== "notifications"
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "qs-notifications-toast"

        anchors {
            top: true
            right: true
        }
        margins {
            top: (ShellState.barVisible ? Theme.barHeight : 0) + 8
            right: 8
        }
        implicitWidth: 360
        implicitHeight: toastCol.implicitHeight

        Column {
            id: toastCol
            width: 360
            spacing: 6

            Repeater {
                model: root.activeToasts
                delegate: Rectangle {
                    id: toastCard
                    required property var modelData
                    readonly property bool isCritical: modelData.urgency === NotificationUrgency.Critical
                    readonly property int timeoutMs: isCritical ? 0 : (modelData.urgency === NotificationUrgency.Low ? 3000 : 6000)

                    width: 360
                    height: tInner.implicitHeight + 20
                    radius: Theme.cardRadius
                    color: Theme.cardBg
                    border.width: 1
                    border.color: isCritical ? Theme.danger : Theme.border
                    clip: true
                    opacity: 0
                    x: 16

                    Component.onCompleted: {
                        opacity = 1
                        x = 0
                    }

                    Behavior on opacity { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
                    Behavior on x { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }

                    // Thin timeout progress bar at bottom
                    Rectangle {
                        visible: toastCard.timeoutMs > 0
                        anchors {
                            left: parent.left
                            bottom: parent.bottom
                        }
                        height: 2
                        color: toastCard.isCritical ? Theme.danger : Theme.accent
                        opacity: 0.7
                        width: toastCard.width

                        NumberAnimation on width {
                            from: toastCard.width
                            to: 0
                            duration: toastCard.timeoutMs
                            running: toastCard.timeoutMs > 0
                        }
                    }

                    Timer {
                        running: toastCard.timeoutMs > 0
                        interval: toastCard.timeoutMs
                        repeat: false
                        onTriggered: root.removeToast(toastCard.modelData.id)
                    }

                    Column {
                        id: tInner
                        anchors {
                            top: parent.top
                            left: parent.left
                            right: parent.right
                            margins: 10
                        }
                        spacing: 4

                        Row {
                            width: parent.width
                            spacing: 6

                            Text {
                                width: parent.width - 24
                                text: toastCard.modelData.summary || toastCard.modelData.appName || "Notification"
                                color: toastCard.isCritical ? Theme.danger : Theme.text
                                font.family: Theme.fontFamily
                                font.pixelSize: 12
                                font.bold: true
                                elide: Text.ElideRight
                            }

                            Text {
                                text: "×"
                                color: tCloseM.containsMouse ? Theme.danger : Theme.muted
                                font.family: Theme.fontFamily
                                font.pixelSize: 13
                                Behavior on color { ColorAnimation { duration: Theme.animFast } }
                                MouseArea {
                                    id: tCloseM
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: root.dismissNotif(toastCard.modelData)
                                }
                            }
                        }

                        Text {
                            visible: !!toastCard.modelData.body
                            width: parent.width
                            text: toastCard.modelData.body || ""
                            color: Theme.textDim
                            font.family: Theme.fontFamily
                            font.pixelSize: 11
                            wrapMode: Text.Wrap
                        }

                        Row {
                            visible: toastCard.modelData.actions && toastCard.modelData.actions.length > 0
                            spacing: 6
                            topPadding: 4
                            Repeater {
                                model: toastCard.modelData.actions
                                delegate: Rectangle {
                                    required property var modelData
                                    width: actLbl.implicitWidth + 14
                                    height: 22
                                    radius: Theme.itemRadius
                                    color: actM.containsMouse ? Theme.accent : Theme.surface
                                    border.width: 1
                                    border.color: Theme.border
                                    Behavior on color { ColorAnimation { duration: Theme.animFast } }
                                    Text {
                                        id: actLbl
                                        anchors.centerIn: parent
                                        text: modelData.text
                                        color: actM.containsMouse ? Theme.bg : Theme.accent
                                        font.family: Theme.fontFamily
                                        font.pixelSize: 10
                                    }
                                    MouseArea {
                                        id: actM
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: {
                                            modelData.invoke()
                                            root.dismissNotif(toastCard.modelData)
                                        }
                                    }
                                }
                            }
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        z: -1
                        onClicked: root.removeToast(toastCard.modelData.id)
                    }
                }
            }
        }
    }

    // Control Center (hover from notification icon in bar)
    HoverPopover {
        panelName: "notifications"
        alignRight: true
        rightMargin: 8

        Item {
            width: 360
            height: Math.min(540, ccCol.implicitHeight + 28)

            Column {
                id: ccCol
                anchors {
                    top: parent.top
                    left: parent.left
                    right: parent.right
                    topMargin: 14
                    leftMargin: 12
                    rightMargin: 12
                }
                spacing: 8

                // Title + Clear
                Item {
                    width: ccCol.width
                    height: 26

                    Text {
                        anchors.left: parent.left
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Notifications"
                        color: Theme.text
                        font.family: Theme.fontFamily
                        font.pixelSize: 13
                        font.bold: true
                    }

                    Rectangle {
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        width: clrLbl.implicitWidth + 16
                        height: 24
                        radius: Theme.itemRadius
                        color: clrM.containsMouse ? Theme.accent : Theme.surface
                        border.width: 1
                        border.color: clrM.containsMouse ? Theme.accent : Theme.border
                        Behavior on color { ColorAnimation { duration: Theme.animFast } }
                        Behavior on border.color { ColorAnimation { duration: Theme.animFast } }
                        Text {
                            id: clrLbl
                            anchors.centerIn: parent
                            text: "Clear"
                            color: clrM.containsMouse ? Theme.bg : Theme.accent
                            font.family: Theme.fontFamily
                            font.pixelSize: 11
                        }
                        MouseArea {
                            id: clrM
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.clearAll()
                        }
                    }
                }

                // DND Toggle
                Item {
                    width: ccCol.width
                    height: 28

                    Text {
                        anchors.left: parent.left
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Do Not Disturb"
                        color: Theme.textDim
                        font.family: Theme.fontFamily
                        font.pixelSize: 12
                    }

                    Rectangle {
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        width: 44
                        height: 20
                        radius: 10
                        color: ShellState.dnd ? Theme.accent : Theme.surface
                        border.width: 1
                        border.color: ShellState.dnd ? Theme.accent : Theme.border
                        Behavior on color { ColorAnimation { duration: Theme.animFast } }
                        Behavior on border.color { ColorAnimation { duration: Theme.animFast } }

                        Rectangle {
                            width: 14
                            height: 14
                            radius: 7
                            anchors.verticalCenter: parent.verticalCenter
                            x: ShellState.dnd ? parent.width - width - 3 : 3
                            color: ShellState.dnd ? Theme.bg : Theme.muted
                            Behavior on x { NumberAnimation { duration: Theme.animNormal; easing.type: Easing.OutCubic } }
                            Behavior on color { ColorAnimation { duration: Theme.animFast } }
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: ShellState.dnd = !ShellState.dnd
                        }
                    }
                }

                Rectangle { width: ccCol.width; height: 1; color: Theme.borderSubtle }

                // List
                Flickable {
                    width: ccCol.width
                    height: Math.min(400, Math.max(48, histCol.implicitHeight))
                    contentHeight: histCol.implicitHeight
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds

                    Column {
                        id: histCol
                        width: parent.width
                        spacing: 6

                        Repeater {
                            model: Array.from(server.trackedNotifications.values).reverse()
                            delegate: Rectangle {
                                id: histCard
                                required property var modelData
                                readonly property bool isCritical: modelData.urgency === NotificationUrgency.Critical
                                width: histCol.width
                                height: hInner.implicitHeight + 16
                                radius: Theme.itemRadius
                                color: Theme.surface
                                border.width: 1
                                border.color: isCritical ? Theme.danger : Theme.borderSubtle

                                Column {
                                    id: hInner
                                    anchors { top: parent.top; left: parent.left; right: parent.right; margins: 8 }
                                    spacing: 3

                                    Row {
                                        width: parent.width
                                        spacing: 6
                                        Text {
                                            width: parent.width - 20
                                            text: histCard.modelData.summary || histCard.modelData.appName || "Notification"
                                            color: histCard.isCritical ? Theme.danger : Theme.text
                                            font.family: Theme.fontFamily
                                            font.pixelSize: 11
                                            font.bold: true
                                            elide: Text.ElideRight
                                        }
                                        Text {
                                            text: "×"
                                            color: hCloseM.containsMouse ? Theme.danger : Theme.muted
                                            font.family: Theme.fontFamily
                                            font.pixelSize: 12
                                            MouseArea {
                                                id: hCloseM
                                                anchors.fill: parent
                                                hoverEnabled: true
                                                cursorShape: Qt.PointingHandCursor
                                                onClicked: root.dismissNotif(histCard.modelData)
                                            }
                                        }
                                    }

                                    Text {
                                        visible: !!histCard.modelData.body
                                        width: parent.width
                                        text: histCard.modelData.body || ""
                                        color: Theme.textDim
                                        font.family: Theme.fontFamily
                                        font.pixelSize: 10
                                        wrapMode: Text.Wrap
                                    }
                                }
                            }
                        }

                        Text {
                            visible: server.trackedNotifications.values.length === 0
                            width: histCol.width
                            topPadding: 14
                            bottomPadding: 14
                            horizontalAlignment: Text.AlignHCenter
                            text: "No notifications"
                            color: Theme.muted
                            font.family: Theme.fontFamily
                            font.pixelSize: 11
                        }
                    }
                }
            }
        }
    }
}
