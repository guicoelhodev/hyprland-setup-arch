import QtQuick
import Quickshell
import ".."

HoverPopover {
    id: root
    panelName: "power"
    alignRight: true
    rightMargin: 8
    interactiveFocus: true

    property int selectedIndex: 0

    readonly property var items: [
        { icon: "󰐥", label: "Desligar", color: Theme.danger, cmd: ["hyprshutdown", "-t", "Desligando...", "--post-cmd", "systemctl poweroff"] },
        { icon: "󰜉", label: "Reiniciar", color: Theme.warning, cmd: ["hyprshutdown", "-t", "Reiniciando...", "--post-cmd", "systemctl reboot"] },
        { icon: "󰤄", label: "Suspender", color: Theme.accent, cmd: ["systemctl", "suspend"] }
    ]

    function executeItem(index) {
        if (index < 0 || index >= root.items.length) return
        const cmd = root.items[index].cmd
        ShellState.closeAll()
        Quickshell.execDetached(cmd)
    }

    onOpened: {
        selectedIndex = 0
        col.forceActiveFocus()
    }

    Item {
        width: 224
        height: col.implicitHeight + 20

        Column {
            id: col
            anchors {
                top: parent.top
                left: parent.left
                right: parent.right
                topMargin: 12
                leftMargin: 8
                rightMargin: 8
            }
            spacing: 3
            focus: true

            Keys.onUpPressed: root.selectedIndex = (root.selectedIndex - 1 + root.items.length) % root.items.length
            Keys.onDownPressed: root.selectedIndex = (root.selectedIndex + 1) % root.items.length
            Keys.onReturnPressed: root.executeItem(root.selectedIndex)
            Keys.onEnterPressed: root.executeItem(root.selectedIndex)
            Keys.onPressed: (event) => {
                if (event.key === Qt.Key_K) {
                    root.selectedIndex = (root.selectedIndex - 1 + root.items.length) % root.items.length
                    event.accepted = true
                } else if (event.key === Qt.Key_J) {
                    root.selectedIndex = (root.selectedIndex + 1) % root.items.length
                    event.accepted = true
                }
            }

            Repeater {
                model: root.items
                delegate: Rectangle {
                    required property var modelData
                    required property int index
                    readonly property bool selected: root.selectedIndex === index
                    width: col.width
                    height: 36
                    radius: Theme.itemRadius
                    color: selected ? Theme.surfaceHover : "transparent"
                    border.width: 1
                    border.color: selected ? Theme.border : "transparent"
                    Behavior on color { ColorAnimation { duration: Theme.animFast } }
                    Behavior on border.color { ColorAnimation { duration: Theme.animFast } }

                    Row {
                        anchors {
                            verticalCenter: parent.verticalCenter
                            left: parent.left
                            leftMargin: 12
                        }
                        spacing: 12

                        Text {
                            text: modelData.icon
                            font.family: Theme.fontFamily
                            font.pixelSize: 14
                            color: modelData.color
                            anchors.verticalCenter: parent.verticalCenter
                        }

                        Text {
                            text: modelData.label
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSize
                            color: selected ? Theme.text : Theme.textDim
                            anchors.verticalCenter: parent.verticalCenter
                            Behavior on color { ColorAnimation { duration: Theme.animFast } }
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onEntered: root.selectedIndex = index
                        onClicked: root.executeItem(index)
                    }
                }
            }
        }
    }
}
