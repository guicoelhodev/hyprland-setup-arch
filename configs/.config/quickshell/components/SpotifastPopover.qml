import QtQuick
import Quickshell
import Quickshell.Services.Mpris
import ".."

HoverPopover {
    id: root
    panelName: "spotifast"
    alignRight: true
    rightMargin: 12

    property real lastNonZeroVol: 0.7

    readonly property var player: {
        const players = Mpris.players.values
        for (let i = 0; i < players.length; i++) {
            const p = players[i]
            const key = ((p.identity || "") + " " + (p.dbusName || "") + " " + (p.desktopEntry || "")).toLowerCase()
            if (key.indexOf("spotifast") !== -1) return p
        }
        for (let i = 0; i < players.length; i++) {
            const p = players[i]
            const key = ((p.identity || "") + " " + (p.dbusName || "") + " " + (p.desktopEntry || "")).toLowerCase()
            if (key.indexOf("spotify") !== -1) return p
        }
        return players.length > 0 ? players[0] : null
    }

    function launchPlayer() {
        Quickshell.execDetached([
            "sh", "-c",
            "if command -v spotifast >/dev/null 2>&1; then exec spotifast show; elif command -v spotify >/dev/null 2>&1; then exec spotify; fi"
        ])
    }

    readonly property bool isSpotifyPlayer: {
        if (!player) return false
        const key = ((player.identity || "") + " " + (player.dbusName || "") + " " + (player.desktopEntry || "")).toLowerCase()
        return key.indexOf("spotifast") !== -1 || key.indexOf("spotify") !== -1
    }

    readonly property bool isPlaying: player ? player.isPlaying : false
    readonly property int volPct: player && player.volumeSupported ? Math.round(player.volume * 100) : 0
    readonly property color spotifyGreen: "#1db954"
    readonly property color spotifyGreenHover: "#1ed760"
    readonly property color playAccent: isSpotifyPlayer ? spotifyGreen : Theme.accent
    readonly property color playAccentHover: isSpotifyPlayer ? spotifyGreenHover : "#bcebff"

    Item {
        width: 284
        height: cardCol.implicitHeight + 24

        Column {
            id: cardCol
            anchors {
                top: parent.top
                left: parent.left
                right: parent.right
                margins: 12
            }
            spacing: 10

            // Row 1: Compact clickable track header
            Rectangle {
                width: cardCol.width
                height: 54
                radius: 6
                color: headerMouse.containsMouse ? Theme.surface : "transparent"
                Behavior on color { ColorAnimation { duration: Theme.animFast } }

                Row {
                    anchors.fill: parent
                    anchors.margins: 3
                    spacing: 10

                    Rectangle {
                        width: 48
                        height: 48
                        radius: 6
                        color: Theme.surface
                        border.width: 1
                        border.color: Theme.border
                        clip: true

                        Text {
                            anchors.centerIn: parent
                            text: root.isSpotifyPlayer ? "󰓇" : "󰎈"
                            color: root.isSpotifyPlayer ? root.spotifyGreen : Theme.accent
                            font.family: Theme.fontFamily
                            font.pixelSize: 22
                            visible: artImg.status !== Image.Ready
                        }

                        Image {
                            id: artImg
                            anchors.fill: parent
                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                            sourceSize: Qt.size(96, 96)
                            source: root.player && root.player.trackArtUrl ? root.player.trackArtUrl : ""
                        }
                    }

                    Column {
                        width: parent.width - 58
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 2

                        Text {
                            width: parent.width
                            text: root.player ? (root.player.trackTitle || "Sem título") : "Nenhum player ativo"
                            color: Theme.text
                            font.family: Theme.fontFamily
                            font.pixelSize: 12
                            font.bold: true
                            elide: Text.ElideRight
                        }

                        Text {
                            width: parent.width
                            text: root.player ? (root.player.trackArtist || "Artista desconhecido") : "Clique para abrir"
                            color: Theme.muted
                            font.family: Theme.fontFamily
                            font.pixelSize: 10
                            elide: Text.ElideRight
                        }
                    }
                }

                MouseArea {
                    id: headerMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (root.player && root.player.canRaise) {
                            root.player.raise()
                        } else {
                            root.launchPlayer()
                        }
                        ShellState.closeAll()
                    }
                }
            }

            // Row 2: Controls + Volume on the same line
            Item {
                visible: root.player !== null
                width: cardCol.width
                height: 30

                Row {
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 6

                    Rectangle {
                        width: 26
                        height: 26
                        radius: 13
                        anchors.verticalCenter: parent.verticalCenter
                        color: prevM.containsMouse ? Theme.surfaceHover : Theme.surface
                        border.width: 1
                        border.color: Theme.borderSubtle
                        Behavior on color { ColorAnimation { duration: Theme.animFast } }

                        Text {
                            anchors.centerIn: parent
                            text: "󰒮"
                            color: prevM.containsMouse ? Theme.text : Theme.textDim
                            font.family: Theme.fontFamily
                            font.pixelSize: 12
                        }
                        MouseArea {
                            id: prevM
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.player.previous()
                        }
                    }

                    Rectangle {
                        width: 30
                        height: 30
                        radius: 15
                        anchors.verticalCenter: parent.verticalCenter
                        color: playM.containsMouse ? root.playAccentHover : root.playAccent
                        Behavior on color { ColorAnimation { duration: Theme.animFast } }

                        Text {
                            anchors.centerIn: parent
                            anchors.horizontalCenterOffset: root.isPlaying ? 0 : 1
                            text: root.isPlaying ? "󰏤" : "󰐊"
                            color: Theme.bg
                            font.family: Theme.fontFamily
                            font.pixelSize: 14
                        }
                        MouseArea {
                            id: playM
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.player.togglePlaying()
                        }
                    }

                    Rectangle {
                        width: 26
                        height: 26
                        radius: 13
                        anchors.verticalCenter: parent.verticalCenter
                        color: nextM.containsMouse ? Theme.surfaceHover : Theme.surface
                        border.width: 1
                        border.color: Theme.borderSubtle
                        Behavior on color { ColorAnimation { duration: Theme.animFast } }

                        Text {
                            anchors.centerIn: parent
                            text: "󰒭"
                            color: nextM.containsMouse ? Theme.text : Theme.textDim
                            font.family: Theme.fontFamily
                            font.pixelSize: 12
                        }
                        MouseArea {
                            id: nextM
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.player.next()
                        }
                    }
                }

                // Volume slider
                Row {
                    visible: root.player && root.player.volumeSupported
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 6

                    Text {
                        text: root.volPct === 0 ? "󰖁" : (root.volPct < 35 ? "󰕿" : (root.volPct < 70 ? "󰖀" : "󰕾"))
                        color: root.volPct === 0 ? Theme.muted : (volIconM.containsMouse ? Theme.accent : Theme.textDim)
                        font.family: Theme.fontFamily
                        font.pixelSize: 13
                        anchors.verticalCenter: parent.verticalCenter
                        Behavior on color { ColorAnimation { duration: Theme.animFast } }

                        MouseArea {
                            id: volIconM
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (!root.player) return
                                if (root.player.volume > 0.01) {
                                    root.lastNonZeroVol = root.player.volume
                                    root.player.volume = 0
                                } else {
                                    root.player.volume = root.lastNonZeroVol > 0.05 ? root.lastNonZeroVol : 0.7
                                }
                            }
                        }
                    }

                    Item {
                        id: sliderTrack
                        width: 76
                        height: 16
                        anchors.verticalCenter: parent.verticalCenter

                        Rectangle {
                            anchors.verticalCenter: parent.verticalCenter
                            width: parent.width
                            height: 4
                            radius: 2
                            color: Theme.surface

                            Rectangle {
                                width: Math.max(0, Math.min(parent.width, parent.width * (root.player ? root.player.volume : 0)))
                                height: parent.height
                                radius: 2
                                color: volMouse.containsMouse || volMouse.pressed ? Theme.accent : Theme.textDim
                                Behavior on color { ColorAnimation { duration: Theme.animFast } }
                            }
                        }

                        Rectangle {
                            width: 10
                            height: 10
                            radius: 5
                            color: Theme.text
                            anchors.verticalCenter: parent.verticalCenter
                            x: Math.max(0, Math.min(parent.width - width, (parent.width - width) * (root.player ? root.player.volume : 0)))
                        }

                        MouseArea {
                            id: volMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            function setFromX(mx) {
                                if (!root.player) return
                                const v = Math.max(0, Math.min(1, mx / sliderTrack.width))
                                if (v > 0.01) root.lastNonZeroVol = v
                                root.player.volume = v
                            }
                            onPressed: (mouse) => setFromX(mouse.x)
                            onPositionChanged: (mouse) => { if (pressed) setFromX(mouse.x) }
                        }
                    }

                    Text {
                        width: 28
                        horizontalAlignment: Text.AlignRight
                        text: root.volPct + "%"
                        color: Theme.muted
                        font.family: Theme.fontFamily
                        font.pixelSize: 10
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
            }

            // Offline fallback button
            Rectangle {
                visible: root.player === null
                width: cardCol.width
                height: 30
                radius: 6
                color: launchM.containsMouse ? root.spotifyGreenHover : root.spotifyGreen
                Behavior on color { ColorAnimation { duration: Theme.animFast } }

                Text {
                    anchors.centerIn: parent
                    text: "Abrir player"
                    color: Theme.bg
                    font.family: Theme.fontFamily
                    font.pixelSize: 11
                    font.bold: true
                }

                MouseArea {
                    id: launchM
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        root.launchPlayer()
                        ShellState.closeAll()
                    }
                }
            }
        }
    }
}
