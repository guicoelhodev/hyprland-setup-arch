import QtQuick
import Quickshell
import Quickshell.Bluetooth
import ".."

HoverPopover {
    id: root
    panelName: "bluetooth"
    alignRight: true
    rightMargin: 12

    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property bool btEnabled: adapter ? adapter.enabled : false
    readonly property var pairedDevices: {
        const list = Array.from(Bluetooth.devices.values).filter(d => d.paired)
        list.sort((a, b) => {
            if (a.connected !== b.connected) return a.connected ? -1 : 1
            return (a.name || a.deviceName || "").toLowerCase().localeCompare((b.name || b.deviceName || "").toLowerCase())
        })
        return list
    }

    Item {
        width: 300
        height: Math.min(380, col.implicitHeight + 28)

        Column {
            id: col
            anchors {
                top: parent.top
                left: parent.left
                right: parent.right
                topMargin: 14
                leftMargin: 12
                rightMargin: 12
            }
            spacing: 8

            // Header
            Item {
                width: col.width
                height: 26

                Text {
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    text: (root.btEnabled ? "󰂯" : "󰂲") + "  Bluetooth"
                    color: Theme.text
                    font.family: Theme.fontFamily
                    font.pixelSize: 13
                    font.bold: true
                }

                Row {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 6

                    Rectangle {
                        width: 26
                        height: 24
                        radius: Theme.itemRadius
                        color: cfgM.containsMouse ? Theme.surfaceHover : Theme.surface
                        border.width: 1
                        border.color: Theme.border
                        Behavior on color { ColorAnimation { duration: Theme.animFast } }
                        Text {
                            anchors.centerIn: parent
                            text: "󰒓"
                            color: Theme.accent
                            font.family: Theme.fontFamily
                            font.pixelSize: 12
                        }
                        MouseArea {
                            id: cfgM
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                ShellState.closeAll()
                                Quickshell.execDetached(["blueman-manager"])
                            }
                        }
                    }

                    Rectangle {
                        visible: root.adapter !== null
                        width: toggleLbl.implicitWidth + 14
                        height: 24
                        radius: Theme.itemRadius
                        color: toggleM.containsMouse ? (root.btEnabled ? Theme.danger : Theme.accent) : Theme.surface
                        border.width: 1
                        border.color: Theme.border
                        Behavior on color { ColorAnimation { duration: Theme.animFast } }
                        Text {
                            id: toggleLbl
                            anchors.centerIn: parent
                            text: root.btEnabled ? "Desligar" : "Ligar"
                            color: toggleM.containsMouse ? Theme.bg : (root.btEnabled ? Theme.danger : Theme.accent)
                            font.family: Theme.fontFamily
                            font.pixelSize: 10
                            Behavior on color { ColorAnimation { duration: Theme.animFast } }
                        }
                        MouseArea {
                            id: toggleM
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (root.adapter) root.adapter.enabled = !root.adapter.enabled
                            }
                        }
                    }
                }
            }

            Rectangle { width: col.width; height: 1; color: Theme.borderSubtle }

            // Device list
            Flickable {
                visible: root.btEnabled
                width: col.width
                height: Math.min(280, Math.max(36, devCol.implicitHeight))
                contentHeight: devCol.implicitHeight
                clip: true
                boundsBehavior: Flickable.StopAtBounds

                Column {
                    id: devCol
                    width: parent.width
                    spacing: 2

                    Repeater {
                        model: root.pairedDevices
                        delegate: Rectangle {
                            required property var modelData
                            width: devCol.width
                            height: 32
                            radius: Theme.itemRadius
                            color: devM.containsMouse ? Theme.surfaceHover : (modelData.connected ? Theme.accentSoft : "transparent")
                            Behavior on color { ColorAnimation { duration: Theme.animFast } }

                            Row {
                                anchors {
                                    verticalCenter: parent.verticalCenter
                                    left: parent.left
                                    right: parent.right
                                    leftMargin: 8
                                    rightMargin: 8
                                }
                                spacing: 8

                                Text {
                                    text: modelData.connected ? "●" : "○"
                                    color: modelData.connected ? Theme.accent : Theme.subtle
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 10
                                    anchors.verticalCenter: parent.verticalCenter
                                }

                                Text {
                                    width: parent.width - (modelData.batteryAvailable ? 72 : 30)
                                    text: modelData.name || modelData.deviceName || modelData.address
                                    color: modelData.connected ? Theme.accent : Theme.text
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 11
                                    elide: Text.ElideRight
                                    anchors.verticalCenter: parent.verticalCenter
                                }

                                Text {
                                    visible: modelData.batteryAvailable
                                    width: 34
                                    horizontalAlignment: Text.AlignRight
                                    text: modelData.batteryAvailable ? (Math.round(modelData.battery * 100) + "%") : ""
                                    color: Theme.muted
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 10
                                    anchors.verticalCenter: parent.verticalCenter
                                }
                            }

                            MouseArea {
                                id: devM
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    if (modelData.connected) modelData.disconnect()
                                    else modelData.connect()
                                }
                            }
                        }
                    }

                    Text {
                        visible: root.pairedDevices.length === 0
                        width: devCol.width
                        topPadding: 10
                        bottomPadding: 10
                        horizontalAlignment: Text.AlignHCenter
                        text: "Nenhum dispositivo pareado"
                        color: Theme.muted
                        font.family: Theme.fontFamily
                        font.pixelSize: 11
                    }
                }
            }

            Text {
                visible: !root.btEnabled
                width: col.width
                topPadding: 8
                bottomPadding: 8
                horizontalAlignment: Text.AlignHCenter
                text: "Bluetooth desligado"
                color: Theme.muted
                font.family: Theme.fontFamily
                font.pixelSize: 11
            }
        }
    }
}
