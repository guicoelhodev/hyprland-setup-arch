import QtQuick
import Quickshell
import Quickshell.Io
import ".."

PopoverBackdrop {
    id: root
    open: ShellState.activePanel === "wallpaper"
    contentAlignH: Qt.AlignHCenter
    contentAlignV: Qt.AlignVCenter
    onDismissed: ShellState.closeAll()

    property string wallDir: ""
    property string lastWallKey: ""
    property var allWalls: []
    property string query: ""

    function fileUrl(path) {
        return "file://" + path.replace(/%/g, "%25").replace(/#/g, "%23").replace(/\?/g, "%3F")
    }

    readonly property var walls: {
        const q = query.trim().toLowerCase()
        if (!q) return allWalls
        return allWalls.filter(w => w.rel.toLowerCase().indexOf(q) !== -1)
    }

    function applyWallpaper(wall) {
        ShellState.closeAll()
        const cmd = [
            "sh", "-c",
            "SEL=\"$1\"; NAME=\"$2\"; " +
            "HYPRPAPER=\"$HOME/.config/hypr/hyprpaper.conf\"; " +
            "HYPRLOCK=\"$HOME/.config/hypr/hyprlock.conf\"; " +
            "printf 'wallpaper {\\n    monitor =\\n    path = %s\\n    fit_mode = cover\\n}\\nsplash = false\\n' \"$SEL\" > \"$HYPRPAPER\"; " +
            "if [ -f \"$HYPRLOCK\" ]; then sed -i \"s|^[[:space:]]*path[[:space:]]*=.*|    path = $SEL|\" \"$HYPRLOCK\"; fi; " +
            "if ! hyprctl hyprpaper wallpaper \",$SEL,cover\" >/dev/null 2>&1; then pkill -x hyprpaper 2>/dev/null || true; sleep 0.2; setsid -f hyprpaper </dev/null >/dev/null 2>&1; fi; " +
            "notify-send 'Wallpaper' \"$NAME\"",
            "sh", wall.path, wall.rel
        ]
        Quickshell.execDetached(cmd)
    }

    Process {
        id: listProc
        command: ["sh", "-c",
            "DIR=\"$HOME/wallpapers\"; [ -d \"$DIR\" ] || DIR=\"$HOME/Wallpapers\"; printf '%s\\n' \"$DIR\"; " +
            "[ -d \"$DIR\" ] && find \"$DIR\" -maxdepth 2 -type f \\( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' -o -iname '*.bmp' \\) | sort || true"
        ]
        stdout: StdioCollector {
            onStreamFinished: {
                const raw = text.split("\n").filter(l => l.trim().length > 0)
                if (raw.length === 0) {
                    root.lastWallKey = ""
                    root.allWalls = []
                    return
                }
                const key = raw.join("\n")
                if (key === root.lastWallKey) return
                root.lastWallKey = key
                const dir = raw[0]
                root.wallDir = dir
                root.allWalls = raw.slice(1).map(p => ({
                    path: p,
                    rel: p.startsWith(dir + "/") ? p.slice(dir.length + 1) : p
                }))
            }
        }
    }

    Component.onCompleted: listProc.running = true

    onOpenChanged: {
        if (open) {
            query = ""
            input.text = ""
            input.forceActiveFocus()
            gridView.contentY = 0
            listProc.running = true
        }
    }

    Rectangle {
        width: 1176
        height: 644
        radius: Theme.cardRadius
        color: Theme.cardBg
        border.width: 1
        border.color: Theme.border
        clip: true

        Column {
            anchors { fill: parent; topMargin: 14; leftMargin: 14; rightMargin: 14; bottomMargin: 14 }
            spacing: 12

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
                        text: "wallpaper"
                        color: Theme.accent
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSize
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    TextInput {
                        id: input
                        width: parent.width - 96
                        height: parent.height
                        verticalAlignment: TextInput.AlignVCenter
                        color: Theme.text
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSize
                        clip: true
                        selectByMouse: true
                        onTextChanged: root.query = text
                        Keys.onEscapePressed: ShellState.closeAll()
                        Keys.onReturnPressed: { if (root.walls.length > 0) root.applyWallpaper(root.walls[0]) }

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

            Item {
                width: parent.width
                height: parent.height - 48
                clip: true

                GridView {
                    id: gridView
                    readonly property int cols: 5
                    readonly property int gap: 12
                    anchors {
                        top: parent.top
                        bottom: parent.bottom
                        left: parent.left
                        right: parent.right
                        rightMargin: -gap
                    }
                    cellWidth: Math.floor(width / cols)
                    cellHeight: 170 + gap
                    cacheBuffer: 360
                    boundsBehavior: Flickable.StopAtBounds
                    model: root.walls

                    delegate: Item {
                        required property var modelData
                        width: gridView.cellWidth
                        height: gridView.cellHeight

                        Rectangle {
                            width: parent.width - gridView.gap
                            height: 170
                            radius: Theme.itemRadius
                            color: wMouse.containsMouse ? Theme.accent : Theme.surface
                            border.width: 1
                            border.color: wMouse.containsMouse ? Theme.accent : Theme.border
                            Behavior on color { ColorAnimation { duration: Theme.animFast } }
                            Behavior on border.color { ColorAnimation { duration: Theme.animFast } }

                            Column {
                                anchors { fill: parent; margins: 8 }
                                spacing: 6

                                Rectangle {
                                    width: parent.width
                                    height: parent.height - 24
                                    radius: 3
                                    color: Theme.bg
                                    clip: true

                                    Image {
                                        id: thumb
                                        anchors.fill: parent
                                        fillMode: Image.PreserveAspectCrop
                                        asynchronous: true
                                        cache: true
                                        sourceSize: Qt.size(280, 180)
                                        source: root.fileUrl(modelData.path)
                                        opacity: status === Image.Ready ? 1.0 : 0.0
                                        Behavior on opacity { NumberAnimation { duration: Theme.animFast } }
                                    }
                                }

                                Text {
                                    width: parent.width
                                    horizontalAlignment: Text.AlignHCenter
                                    text: modelData.rel
                                    color: wMouse.containsMouse ? Theme.bg : Theme.text
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 10
                                    elide: Text.ElideMiddle
                                }
                            }

                            MouseArea {
                                id: wMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.applyWallpaper(modelData)
                            }
                        }
                    }
                }
            }
        }
    }
}
