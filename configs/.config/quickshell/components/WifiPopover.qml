import QtQuick
import Quickshell
import Quickshell.Io
import ".."

HoverPopover {
    id: root
    panelName: "wifi"
    alignRight: true
    rightMargin: 12
    interactiveFocus: true

    property bool wifiEnabled: true
    property bool busy: false
    property string statusMsg: ""
    property var networks: []
    property var passwordTarget: null

    onPasswordTargetChanged: {
        if (root.open) ShellState.holdPanelOpen = (passwordTarget !== null)
    }

    function signalIcon(sig) {
        if (sig >= 80) return "󰤨"
        if (sig >= 60) return "󰤥"
        if (sig >= 40) return "󰤢"
        if (sig >= 20) return "󰤟"
        return "󰤯"
    }

    function refresh(rescan) {
        busy = true
        statusMsg = rescan ? "Buscando redes..." : "Carregando..."
        scanProc.command = ["sh", "-c",
            "STATE=$(nmcli radio wifi 2>/dev/null); echo \"STATE:$STATE\"; " +
            "if [ \"$STATE\" = \"enabled\" ]; then " +
            (rescan ? "nmcli device wifi rescan >/dev/null 2>&1 || true; sleep 1; " : "") +
            "nmcli -t -f NAME connection show 2>/dev/null | sed 's/^/SAVED:/'; " +
            "nmcli --terse --fields IN-USE,SECURITY,SIGNAL,SSID device wifi list 2>/dev/null | sed 's/^/NET:/'; " +
            "fi"
        ]
        scanProc.running = true
    }

    function runAction(cmd, msg) {
        busy = true
        statusMsg = msg
        actionProc.command = cmd
        actionProc.running = true
    }

    function splitTerse(line) {
        const out = []
        let cur = ""
        for (let i = 0; i < line.length; i++) {
            const c = line[i]
            if (c === "\\" && i + 1 < line.length) {
                cur += line[++i]
            } else if (c === ":") {
                out.push(cur)
                cur = ""
            } else {
                cur += c
            }
        }
        out.push(cur)
        return out
    }

    function connectNetwork(net) {
        if (net.saved) {
            runAction(["nmcli", "connection", "up", "id", net.ssid], "Conectando a " + net.ssid + "...")
        } else if (net.sec && net.sec !== "--") {
            passwordTarget = net
            passInput.text = ""
            passInput.forceActiveFocus()
        } else {
            runAction(["nmcli", "device", "wifi", "connect", net.ssid], "Conectando a " + net.ssid + "...")
        }
    }

    Process {
        id: scanProc
        stdout: StdioCollector {
            onStreamFinished: {
                root.busy = false
                root.statusMsg = ""
                const lines = text.split("\n")
                const saved = {}
                const nets = {}
                let enabled = false

                for (const raw of lines) {
                    if (raw.startsWith("STATE:")) {
                        enabled = raw.slice(6).trim() === "enabled"
                    } else if (raw.startsWith("SAVED:")) {
                        const n = raw.slice(6).trim()
                        if (n) saved[n] = true
                    } else if (raw.startsWith("NET:")) {
                        const parts = root.splitTerse(raw.slice(4))
                        if (parts.length < 4) continue
                        const active = parts[0].trim() === "*"
                        const sec = parts[1].trim()
                        const sig = parseInt(parts[2].trim(), 10) || 0
                        const ssid = parts.slice(3).join(":").trim()
                        if (!ssid) continue
                        const prev = nets[ssid]
                        if (!prev || (active && !prev.active) || (active === prev.active && sig > prev.sig)) {
                            nets[ssid] = { ssid: ssid, active: active, sec: sec, sig: sig, saved: !!saved[ssid] }
                        }
                    }
                }

                const list = Object.values(nets)
                list.sort((a, b) => {
                    if (a.active !== b.active) return a.active ? -1 : 1
                    if (a.sig !== b.sig) return b.sig - a.sig
                    return a.ssid.toLowerCase().localeCompare(b.ssid.toLowerCase())
                })

                root.wifiEnabled = enabled
                root.networks = list
            }
        }
    }

    Process {
        id: actionProc
        onExited: (code) => {
            if (code === 0) {
                Quickshell.execDetached(["notify-send", "Wi-Fi", "Operação concluída"])
            } else {
                Quickshell.execDetached(["notify-send", "-u", "critical", "Wi-Fi", "Falha na operação"])
            }
            root.passwordTarget = null
            root.refresh(false)
        }
    }

    onOpened: {
        passwordTarget = null
        refresh(false)
    }

    onPanelClosed: {
        passwordTarget = null
        ShellState.holdPanelOpen = false
    }

    Item {
        width: 360
        height: Math.min(460, col.implicitHeight + 28)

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
                    text: "󰤨  Wi-Fi"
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
                        visible: root.wifiEnabled
                        width: 26; height: 24; radius: Theme.itemRadius
                        color: rescanM.containsMouse ? Theme.surfaceHover : Theme.surface
                        border.width: 1; border.color: Theme.border
                        Behavior on color { ColorAnimation { duration: Theme.animFast } }
                        Text { anchors.centerIn: parent; text: "󰑐"; color: Theme.accent; font.family: Theme.fontFamily; font.pixelSize: 12 }
                        MouseArea { id: rescanM; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.refresh(true) }
                    }

                    Rectangle {
                        width: toggleLbl.implicitWidth + 14; height: 24; radius: Theme.itemRadius
                        color: toggleM.containsMouse ? (root.wifiEnabled ? Theme.danger : Theme.accent) : Theme.surface
                        border.width: 1; border.color: Theme.border
                        Behavior on color { ColorAnimation { duration: Theme.animFast } }
                        Text {
                            id: toggleLbl
                            anchors.centerIn: parent
                            text: root.wifiEnabled ? "Desligar" : "Ligar"
                            color: toggleM.containsMouse ? Theme.bg : (root.wifiEnabled ? Theme.danger : Theme.accent)
                            font.family: Theme.fontFamily
                            font.pixelSize: 10
                            Behavior on color { ColorAnimation { duration: Theme.animFast } }
                        }
                        MouseArea {
                            id: toggleM
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.runAction(["nmcli", "radio", "wifi", root.wifiEnabled ? "off" : "on"], root.wifiEnabled ? "Desligando..." : "Ligando...")
                        }
                    }
                }
            }

            Rectangle { width: col.width; height: 1; color: Theme.borderSubtle }

            Text {
                visible: root.statusMsg !== ""
                text: root.statusMsg
                color: Theme.muted
                font.family: Theme.fontFamily
                font.pixelSize: 11
            }

            // Password prompt inline
            Column {
                visible: root.passwordTarget !== null
                width: col.width
                spacing: 6

                Text {
                    text: root.passwordTarget ? ("Senha para: " + root.passwordTarget.ssid) : ""
                    color: Theme.accent
                    font.family: Theme.fontFamily
                    font.pixelSize: 11
                }

                Rectangle {
                    width: col.width
                    height: 30
                    radius: Theme.itemRadius
                    color: Theme.surface
                    border.width: 1
                    border.color: Theme.accent

                    TextInput {
                        id: passInput
                        anchors { fill: parent; leftMargin: 8; rightMargin: 8 }
                        verticalAlignment: TextInput.AlignVCenter
                        echoMode: TextInput.Password
                        color: Theme.text
                        font.family: Theme.fontFamily
                        font.pixelSize: 11
                        clip: true
                        onAccepted: {
                            if (root.passwordTarget && text) {
                                root.runAction(["nmcli", "device", "wifi", "connect", root.passwordTarget.ssid, "password", text], "Conectando...")
                            }
                        }
                        Keys.onEscapePressed: root.passwordTarget = null
                    }
                }

                Row {
                    spacing: 6
                    Rectangle {
                        width: 80; height: 24; radius: Theme.itemRadius
                        color: connM.containsMouse ? Theme.accent : Theme.surface
                        border.width: 1; border.color: Theme.accent
                        Behavior on color { ColorAnimation { duration: Theme.animFast } }
                        Text { anchors.centerIn: parent; text: "Conectar"; color: connM.containsMouse ? Theme.bg : Theme.accent; font.family: Theme.fontFamily; font.pixelSize: 10 }
                        MouseArea {
                            id: connM; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (root.passwordTarget && passInput.text) {
                                    root.runAction(["nmcli", "device", "wifi", "connect", root.passwordTarget.ssid, "password", passInput.text], "Conectando...")
                                }
                            }
                        }
                    }
                    Rectangle {
                        width: 72; height: 24; radius: Theme.itemRadius
                        color: cancelM.containsMouse ? Theme.surfaceHover : Theme.surface
                        border.width: 1; border.color: Theme.border
                        Behavior on color { ColorAnimation { duration: Theme.animFast } }
                        Text { anchors.centerIn: parent; text: "Cancelar"; color: Theme.muted; font.family: Theme.fontFamily; font.pixelSize: 10 }
                        MouseArea { id: cancelM; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.passwordTarget = null }
                    }
                }
            }

            // Network list
            Flickable {
                visible: root.wifiEnabled && root.passwordTarget === null
                width: col.width
                height: Math.min(340, netCol.implicitHeight)
                contentHeight: netCol.implicitHeight
                clip: true
                boundsBehavior: Flickable.StopAtBounds

                Column {
                    id: netCol
                    width: parent.width
                    spacing: 2

                    Repeater {
                        model: root.networks
                        delegate: Rectangle {
                            required property var modelData
                            width: netCol.width
                            height: 30
                            radius: Theme.itemRadius
                            color: rowM.containsMouse ? Theme.surfaceHover : (modelData.active ? Theme.accentSoft : "transparent")
                            Behavior on color { ColorAnimation { duration: Theme.animFast } }

                            Row {
                                anchors { verticalCenter: parent.verticalCenter; left: parent.left; right: parent.right; leftMargin: 8; rightMargin: 8 }
                                spacing: 8

                                Text {
                                    text: modelData.active ? "●" : " "
                                    color: Theme.accent
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 10
                                    anchors.verticalCenter: parent.verticalCenter
                                }

                                Text {
                                    text: root.signalIcon(modelData.sig)
                                    color: modelData.active ? Theme.accent : Theme.textDim
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 13
                                    anchors.verticalCenter: parent.verticalCenter
                                }

                                Text {
                                    width: parent.width - 96
                                    text: modelData.ssid
                                    color: modelData.active ? Theme.accent : Theme.text
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 11
                                    elide: Text.ElideRight
                                    anchors.verticalCenter: parent.verticalCenter
                                }

                                Text {
                                    text: (modelData.sec && modelData.sec !== "--") ? "󰌾" : " "
                                    color: Theme.muted
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 11
                                    anchors.verticalCenter: parent.verticalCenter
                                }

                                Text {
                                    width: 30
                                    horizontalAlignment: Text.AlignRight
                                    text: modelData.sig + "%"
                                    color: Theme.muted
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 10
                                    anchors.verticalCenter: parent.verticalCenter
                                }
                            }

                            MouseArea {
                                id: rowM
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.connectNetwork(modelData)
                            }
                        }
                    }

                    Text {
                        visible: !root.busy && root.networks.length === 0
                        width: netCol.width
                        topPadding: 12
                        horizontalAlignment: Text.AlignHCenter
                        text: "Nenhuma rede encontrada"
                        color: Theme.muted
                        font.family: Theme.fontFamily
                        font.pixelSize: 11
                    }
                }
            }

            Text {
                visible: !root.wifiEnabled && !root.busy
                width: col.width
                topPadding: 8
                bottomPadding: 8
                horizontalAlignment: Text.AlignHCenter
                text: "Wi-Fi desligado"
                color: Theme.muted
                font.family: Theme.fontFamily
                font.pixelSize: 11
            }
        }
    }
}
