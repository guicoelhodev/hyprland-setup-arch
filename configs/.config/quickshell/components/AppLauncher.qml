import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import ".."

PopoverBackdrop {
    id: root
    open: ShellState.activePanel === "launcher"
    contentAlignH: Qt.AlignHCenter
    contentAlignV: Qt.AlignVCenter
    onDismissed: ShellState.closeAll()

    property string query: ""
    property int selectedIndex: 0
    readonly property string historyPath: Quickshell.statePath("launcher-history.json")
    property var usageMap: ({})

    Process {
        id: loadHistory
        command: ["sh", "-c", "cat \"$1\" 2>/dev/null || echo '{}'", "sh", root.historyPath]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const parsed = JSON.parse(text.trim() || "{}")
                    if (parsed && typeof parsed === "object") {
                        root.usageMap = parsed
                    }
                } catch (e) {}
            }
        }
    }

    Component.onCompleted: loadHistory.running = true

    function recordUsage(entryId) {
        if (!entryId) return
        const next = Object.assign({}, usageMap)
        const prev = next[entryId] || { count: 0, lastUsed: 0 }
        next[entryId] = {
            count: (prev.count || 0) + 1,
            lastUsed: Date.now()
        }
        usageMap = next
        Quickshell.execDetached([
            "sh", "-c",
            "mkdir -p \"$(dirname \"$1\")\" && printf '%s' \"$2\" > \"$1\"",
            "sh", root.historyPath, JSON.stringify(next)
        ])
    }

    readonly property var apps: {
        const list = Array.from(DesktopEntries.applications.values).filter(e => !e.noDisplay)
        const q = query.trim().toLowerCase()
        const filtered = q ? list.filter(e => {
            const hay = [
                e.name || "",
                e.genericName || "",
                e.comment || "",
                (e.keywords || []).join(" ")
            ].join(" ").toLowerCase()
            return hay.indexOf(q) !== -1
        }) : list
        const map = usageMap
        filtered.sort((a, b) => {
            if (q) {
                const aPrefix = (a.name || "").toLowerCase().startsWith(q)
                const bPrefix = (b.name || "").toLowerCase().startsWith(q)
                if (aPrefix !== bPrefix) return aPrefix ? -1 : 1
            }
            const ua = map[a.id || a.name] || { count: 0, lastUsed: 0 }
            const ub = map[b.id || b.name] || { count: 0, lastUsed: 0 }
            if ((ub.count || 0) !== (ua.count || 0)) return (ub.count || 0) - (ua.count || 0)
            if ((ub.lastUsed || 0) !== (ua.lastUsed || 0)) return (ub.lastUsed || 0) - (ua.lastUsed || 0)
            return (a.name || "").toLowerCase().localeCompare((b.name || "").toLowerCase())
        })
        return filtered
    }

    function launch(index) {
        if (index < 0 || index >= apps.length) return
        const entry = apps[index]
        recordUsage(entry.id || entry.name)
        ShellState.closeAll()
        entry.execute()
    }

    onOpenChanged: {
        if (open) {
            query = ""
            selectedIndex = 0
            input.text = ""
            input.forceActiveFocus()
        }
    }

    onQueryChanged: selectedIndex = 0

    Rectangle {
        width: 480
        height: 364
        radius: Theme.cardRadius
        color: Theme.cardBg
        border.width: 1
        border.color: Theme.border
        clip: true

        Column {
            anchors {
                fill: parent
                topMargin: 12
                leftMargin: 12
                rightMargin: 12
                bottomMargin: 12
            }
            spacing: 10

            // Input bar
            Rectangle {
                width: parent.width
                height: 36
                radius: Theme.itemRadius
                color: Theme.surface
                border.width: 1
                border.color: input.activeFocus ? Theme.accent : Theme.border
                Behavior on border.color { ColorAnimation { duration: Theme.animFast } }

                Row {
                    anchors {
                        fill: parent
                        leftMargin: 10
                        rightMargin: 10
                    }
                    spacing: 10

                    Text {
                        text: "app"
                        color: Theme.accent
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSize
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    TextInput {
                        id: input
                        width: parent.width - 42
                        height: parent.height
                        verticalAlignment: TextInput.AlignVCenter
                        color: Theme.text
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSize
                        clip: true
                        selectByMouse: true
                        onTextChanged: root.query = text
                        Keys.onEscapePressed: ShellState.closeAll()
                        Keys.onReturnPressed: root.launch(root.selectedIndex)
                        Keys.onEnterPressed: root.launch(root.selectedIndex)
                        Keys.onUpPressed: {
                            if (root.apps.length > 0) {
                                root.selectedIndex = Math.max(0, root.selectedIndex - 1)
                                listView.positionViewAtIndex(root.selectedIndex, ListView.Contain)
                            }
                        }
                        Keys.onDownPressed: {
                            if (root.apps.length > 0) {
                                root.selectedIndex = Math.min(root.apps.length - 1, root.selectedIndex + 1)
                                listView.positionViewAtIndex(root.selectedIndex, ListView.Contain)
                            }
                        }
                        Keys.onPressed: (event) => {
                            if ((event.modifiers & Qt.ControlModifier) && (event.key === Qt.Key_J || event.key === Qt.Key_N)) {
                                if (root.apps.length > 0) {
                                    root.selectedIndex = Math.min(root.apps.length - 1, root.selectedIndex + 1)
                                    listView.positionViewAtIndex(root.selectedIndex, ListView.Contain)
                                }
                                event.accepted = true
                            } else if ((event.modifiers & Qt.ControlModifier) && (event.key === Qt.Key_K || event.key === Qt.Key_P)) {
                                if (root.apps.length > 0) {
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

            // Results list
            ListView {
                id: listView
                width: parent.width
                height: parent.height - 46
                clip: true
                cacheBuffer: 120
                model: root.apps
                boundsBehavior: Flickable.StopAtBounds

                delegate: Rectangle {
                    required property var modelData
                    required property int index
                    width: listView.width
                    height: 34
                    radius: Theme.itemRadius
                    color: root.selectedIndex === index ? Theme.accent : "transparent"
                    Behavior on color { ColorAnimation { duration: 80 } }

                    Row {
                        anchors {
                            verticalCenter: parent.verticalCenter
                            left: parent.left
                            right: parent.right
                            leftMargin: 10
                            rightMargin: 10
                        }
                        spacing: 10

                        Item {
                            width: 20
                            height: 20
                            anchors.verticalCenter: parent.verticalCenter

                            IconImage {
                                id: appIcon
                                anchors.fill: parent
                                implicitSize: 20
                                asynchronous: true
                                mipmap: true
                                source: modelData.icon ? Quickshell.iconPath(modelData.icon, true) : ""
                            }

                            Text {
                                anchors.centerIn: parent
                                visible: appIcon.status !== Image.Ready
                                text: "󰣆"
                                font.family: Theme.fontFamily
                                font.pixelSize: 13
                                color: root.selectedIndex === index ? Theme.bg : Theme.muted
                            }
                        }

                        Text {
                            width: parent.width - 30
                            anchors.verticalCenter: parent.verticalCenter
                            text: modelData.name
                            color: root.selectedIndex === index ? Theme.bg : Theme.text
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSize
                            elide: Text.ElideRight
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onEntered: root.selectedIndex = index
                        onClicked: root.launch(index)
                    }
                }
            }
        }
    }
}
