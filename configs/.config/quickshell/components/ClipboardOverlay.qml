import QtQuick
import Quickshell
import Quickshell.Io
import ".."

PopoverBackdrop {
    id: root
    open: ShellState.activePanel === "clipboard"
    contentAlignH: Qt.AlignHCenter
    contentAlignV: Qt.AlignVCenter
    onDismissed: ShellState.closeAll()

    property var allItems: []
    property string query: ""
    property int selectedIndex: 0

    readonly property var items: {
        const q = query.trim().toLowerCase()
        if (!q) return allItems
        return allItems.filter(line => line.toLowerCase().indexOf(q) !== -1)
    }

    function selectItem(index) {
        if (index < 0 || index >= items.length) return
        const line = items[index]
        ShellState.closeAll()
        Quickshell.execDetached(["sh", "-c", "printf '%s\\n' \"$1\" | cliphist decode | wl-copy", "sh", line])
    }

    Process {
        id: clipProc
        command: ["cliphist", "list"]
        stdout: StdioCollector {
            onStreamFinished: {
                root.allItems = text.split("\n").filter(l => l.trim().length > 0).slice(0, 120)
                root.selectedIndex = 0
            }
        }
    }

    onOpenChanged: {
        if (open) {
            query = ""
            selectedIndex = 0
            input.text = ""
            input.forceActiveFocus()
            clipProc.running = true
        }
    }

    onQueryChanged: selectedIndex = 0

    Rectangle {
        width: 560
        height: 404
        radius: Theme.cardRadius
        color: Theme.cardBg
        border.width: 1
        border.color: Theme.border
        clip: true

        Column {
            anchors { fill: parent; topMargin: 12; leftMargin: 12; rightMargin: 12; bottomMargin: 12 }
            spacing: 10

            Rectangle {
                width: parent.width
                height: 36
                radius: Theme.itemRadius
                color: Theme.surface
                border.width: 1
                border.color: input.activeFocus ? Theme.accent : Theme.border
                Behavior on border.color { ColorAnimation { duration: Theme.animFast } }

                Row {
                    anchors { fill: parent; leftMargin: 10; rightMargin: 10 }
                    spacing: 10

                    Text {
                        text: "clipboard"
                        color: Theme.accent
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSize
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    TextInput {
                        id: input
                        width: parent.width - 90
                        height: parent.height
                        verticalAlignment: TextInput.AlignVCenter
                        color: Theme.text
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSize
                        clip: true
                        selectByMouse: true
                        onTextChanged: root.query = text
                        Keys.onEscapePressed: ShellState.closeAll()
                        Keys.onReturnPressed: root.selectItem(root.selectedIndex)
                        Keys.onEnterPressed: root.selectItem(root.selectedIndex)
                        Keys.onUpPressed: {
                            if (root.items.length > 0) {
                                root.selectedIndex = Math.max(0, root.selectedIndex - 1)
                                listView.positionViewAtIndex(root.selectedIndex, ListView.Contain)
                            }
                        }
                        Keys.onDownPressed: {
                            if (root.items.length > 0) {
                                root.selectedIndex = Math.min(root.items.length - 1, root.selectedIndex + 1)
                                listView.positionViewAtIndex(root.selectedIndex, ListView.Contain)
                            }
                        }
                        Keys.onPressed: (event) => {
                            if ((event.modifiers & Qt.ControlModifier) && (event.key === Qt.Key_J || event.key === Qt.Key_N)) {
                                if (root.items.length > 0) {
                                    root.selectedIndex = Math.min(root.items.length - 1, root.selectedIndex + 1)
                                    listView.positionViewAtIndex(root.selectedIndex, ListView.Contain)
                                }
                                event.accepted = true
                            } else if ((event.modifiers & Qt.ControlModifier) && (event.key === Qt.Key_K || event.key === Qt.Key_P)) {
                                if (root.items.length > 0) {
                                    root.selectedIndex = Math.max(0, root.selectedIndex - 1)
                                    listView.positionViewAtIndex(root.selectedIndex, ListView.Contain)
                                }
                                event.accepted = true
                            }
                        }

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: "search..."
                            color: "#6e7681"
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSize
                            visible: !input.text
                        }
                    }
                }
            }

            ListView {
                id: listView
                width: parent.width
                height: parent.height - 46
                clip: true
                model: root.items
                boundsBehavior: Flickable.StopAtBounds

                delegate: Rectangle {
                    required property string modelData
                    required property int index
                    width: listView.width
                    height: 30
                    radius: Theme.itemRadius
                    color: root.selectedIndex === index ? Theme.accent : "transparent"
                    Behavior on color { ColorAnimation { duration: 80 } }

                    Text {
                        anchors {
                            verticalCenter: parent.verticalCenter
                            left: parent.left
                            right: parent.right
                            leftMargin: 10
                            rightMargin: 10
                        }
                        text: modelData.replace(/^\d+\s+/, "")
                        color: root.selectedIndex === index ? Theme.bg : Theme.text
                        font.family: Theme.fontFamily
                        font.pixelSize: 11
                        elide: Text.ElideRight
                    }

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onEntered: root.selectedIndex = index
                        onClicked: root.selectItem(index)
                    }
                }
            }
        }
    }
}
