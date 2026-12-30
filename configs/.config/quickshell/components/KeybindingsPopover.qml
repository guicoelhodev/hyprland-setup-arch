import QtQuick
import ".."

HoverPopover {
    id: root
    panelName: "keybindings"
    alignRight: false
    interactiveFocus: true

    property string query: ""

    readonly property var sections: [
        {
            title: "Apps & Utilities",
            color: Theme.blue,
            items: [
                { desc: "Kitty terminal", keys: "Super + Enter" },
                { desc: "App launcher (Quickshell)", keys: "Super + D" },
                { desc: "Toggle top bar", keys: "Super + B" },
                { desc: "Yazi file manager", keys: "Super + E" },
                { desc: "Clipboard history", keys: "Super + V" },
                { desc: "Wallpaper picker", keys: "Super + W" },
                { desc: "Area screenshot", keys: "Super + Shift + S" },
                { desc: "Night light filter", keys: "Super + N" }
            ]
        },
        {
            title: "Session",
            color: Theme.danger,
            items: [
                { desc: "Lock screen", keys: "Super + Shift + Esc" },
                { desc: "Power menu", keys: "Super + Shift + E" }
            ]
        },
        {
            title: "Windows & Mouse",
            color: Theme.purple,
            items: [
                { desc: "Close window", keys: "Super + Q" },
                { desc: "Fullscreen", keys: "Super + F" },
                { desc: "Maximize", keys: "Super + M" },
                { desc: "Toggle floating", keys: "Super + T" },
                { desc: "Toggle split", keys: "Super + Shift + I" },
                { desc: "Move window", keys: "Super + Left Click" },
                { desc: "Resize window", keys: "Super + Right Click" }
            ]
        },
        {
            title: "Vim Navigation",
            color: Theme.green,
            items: [
                { desc: "Focus window", keys: "Super + H/J/K/L" },
                { desc: "Swap window", keys: "Super + Ctrl/Alt + H/J/K/L" },
                { desc: "Resize window", keys: "Super + Shift + H/J/K/L" }
            ]
        },
        {
            title: "Workspaces",
            color: Theme.accent,
            items: [
                { desc: "Switch to workspace 1..10", keys: "Super + 1..9, 0" },
                { desc: "Move window to workspace", keys: "Super + Shift + 1..9, 0" }
            ]
        },
        {
            title: "Hardware",
            color: Theme.warning,
            items: [
                { desc: "Audio (wpctl)", keys: "Volume +/- / Mute / Mic" },
                { desc: "Brightness (brightnessctl)", keys: "Brightness +/-" },
                { desc: "Media (playerctl)", keys: "Play / Pause / Next / Prev" }
            ]
        }
    ]

    function filteredSections() {
        const q = query.trim().toLowerCase()
        if (!q) return sections
        const result = []
        for (const s of sections) {
            const matches = s.items.filter(i =>
                i.desc.toLowerCase().indexOf(q) !== -1 ||
                i.keys.toLowerCase().indexOf(q) !== -1 ||
                s.title.toLowerCase().indexOf(q) !== -1
            )
            if (matches.length > 0) {
                result.push({ title: s.title, color: s.color, items: matches })
            }
        }
        return result
    }

    onOpened: {
        query = ""
        searchInput.text = ""
    }

    onPanelClosed: {
        if (ShellState.holdPanelOpen && searchInput.activeFocus) {
            ShellState.holdPanelOpen = false
        }
    }

    Item {
        width: 500
        height: 520

        Column {
            anchors {
                fill: parent
                topMargin: 16
                leftMargin: 16
                rightMargin: 16
                bottomMargin: 14
            }
            spacing: 10

            // Header
            Row {
                width: parent.width
                spacing: 10

                Rectangle {
                    width: 28
                    height: 28
                    radius: Theme.itemRadius
                    color: Theme.surface
                    border.width: 1
                    border.color: Theme.border
                    anchors.verticalCenter: parent.verticalCenter

                    Text {
                        anchors.centerIn: parent
                        text: "󰌌"
                        color: Theme.accent
                        font.family: Theme.fontFamily
                        font.pixelSize: 14
                    }
                }

                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 1

                    Text {
                        text: "Hyprland Keybindings"
                        color: Theme.text
                        font.family: Theme.fontFamily
                        font.pixelSize: 13
                        font.bold: true
                    }
                    Text {
                        text: "Super = Windows key · Click input to filter"
                        color: Theme.muted
                        font.family: Theme.fontFamily
                        font.pixelSize: 10
                    }
                }
            }

            Rectangle {
                width: parent.width
                height: 1
                color: Theme.borderSubtle
            }

            // Search input
            Rectangle {
                width: parent.width
                height: 32
                radius: Theme.itemRadius
                color: Theme.surface
                border.width: 1
                border.color: searchInput.activeFocus ? Theme.accent : Theme.border
                Behavior on border.color { ColorAnimation { duration: Theme.animFast } }

                TextInput {
                    id: searchInput
                    anchors {
                        fill: parent
                        leftMargin: 10
                        rightMargin: 10
                    }
                    verticalAlignment: TextInput.AlignVCenter
                    color: Theme.text
                    font.family: Theme.fontFamily
                    font.pixelSize: 11
                    clip: true
                    selectByMouse: true
                    onTextChanged: root.query = text
                    onActiveFocusChanged: {
                        if (root.open) ShellState.holdPanelOpen = activeFocus
                    }
                    Keys.onEscapePressed: {
                        focus = false
                        ShellState.closeAll()
                    }

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Filter keybindings..."
                        color: Theme.muted
                        font.family: Theme.fontFamily
                        font.pixelSize: 11
                        visible: !searchInput.text
                    }
                }
            }

            // Scrollable list
            Flickable {
                width: parent.width
                height: parent.height - 96
                contentHeight: listCol.implicitHeight
                clip: true
                boundsBehavior: Flickable.StopAtBounds

                Column {
                    id: listCol
                    width: parent.width
                    spacing: 8

                    readonly property var shown: root.filteredSections()

                    Repeater {
                        model: listCol.shown
                        delegate: Rectangle {
                            required property var modelData
                            width: listCol.width
                            height: secCol.implicitHeight + 16
                            radius: Theme.itemRadius
                            color: Theme.surface
                            border.width: 1
                            border.color: Theme.borderSubtle

                            Column {
                                id: secCol
                                anchors {
                                    top: parent.top
                                    left: parent.left
                                    right: parent.right
                                    margins: 8
                                }
                                spacing: 4

                                Text {
                                    text: modelData.title.toUpperCase()
                                    color: modelData.color
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 10
                                    font.bold: true
                                }

                                Repeater {
                                    model: modelData.items
                                    delegate: Item {
                                        required property var modelData
                                        width: secCol.width
                                        height: 24

                                        Text {
                                            anchors.left: parent.left
                                            anchors.verticalCenter: parent.verticalCenter
                                            text: modelData.desc
                                            color: Theme.textDim
                                            font.family: Theme.fontFamily
                                            font.pixelSize: 11
                                        }

                                        Rectangle {
                                            anchors.right: parent.right
                                            anchors.verticalCenter: parent.verticalCenter
                                            width: keyLbl.implicitWidth + 14
                                            height: 20
                                            radius: 4
                                            color: Theme.bg
                                            border.width: 1
                                            border.color: Theme.border

                                            Text {
                                                id: keyLbl
                                                anchors.centerIn: parent
                                                text: modelData.keys
                                                color: Theme.text
                                                font.family: Theme.fontFamily
                                                font.pixelSize: 10
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }

                    Text {
                        visible: listCol.shown.length === 0
                        width: listCol.width
                        horizontalAlignment: Text.AlignHCenter
                        topPadding: 24
                        text: "No matching keybindings"
                        color: Theme.muted
                        font.family: Theme.fontFamily
                        font.pixelSize: 11
                    }
                }
            }
        }
    }
}
