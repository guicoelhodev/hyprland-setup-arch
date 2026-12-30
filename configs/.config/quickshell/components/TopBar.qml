import QtQuick
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Services.Mpris
import Quickshell.Services.Pipewire
import Quickshell.Services.SystemTray
import Quickshell.Services.UPower
import Quickshell.Wayland
import Quickshell.Widgets
import ".."

PanelWindow {
    id: bar
    visible: ShellState.barVisible
    color: Theme.bg
    implicitHeight: Theme.barHeight
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.namespace: "qs-topbar"

    anchors {
        top: true
        left: true
        right: true
    }

    PwObjectTracker {
        objects: [Pipewire.defaultAudioSink]
    }

    readonly property var audioSink: Pipewire.defaultAudioSink
    readonly property real volumeVal: audioSink && audioSink.audio ? audioSink.audio.volume : 0
    readonly property int volumePct: Math.round(volumeVal * 100)
    readonly property bool audioMuted: audioSink && audioSink.audio ? audioSink.audio.muted : false

    readonly property var spotifastPlayer: {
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

    readonly property bool isSpotifyPlayer: {
        if (!spotifastPlayer) return false
        const key = ((spotifastPlayer.identity || "") + " " + (spotifastPlayer.dbusName || "") + " " + (spotifastPlayer.desktopEntry || "")).toLowerCase()
        return key.indexOf("spotifast") !== -1 || key.indexOf("spotify") !== -1
    }

    property string clockText: ""
    readonly property var daysShort: ["Dom", "Seg", "Ter", "Qua", "Qui", "Sex", "Sáb"]
    readonly property var monthsShort: ["jan", "fev", "mar", "abr", "mai", "jun", "jul", "ago", "set", "out", "nov", "dez"]

    function updateClock() {
        const now = new Date()
        const dd = String(now.getDate()).padStart(2, "0")
        const hh = String(now.getHours()).padStart(2, "0")
        const mm = String(now.getMinutes()).padStart(2, "0")
        clockText = daysShort[now.getDay()] + " " + dd + " " + monthsShort[now.getMonth()] + "  " + hh + ":" + mm
    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: bar.updateClock()
    }

    property string netIcon: "󰒢"
    property bool netConnected: false

    Process {
        id: netPoll
        command: ["sh", "-c", "nmcli -t -f TYPE,STATE device 2>/dev/null; echo '---'; nmcli -t -f IN-USE,SIGNAL device wifi list --rescan no 2>/dev/null"]
        stdout: StdioCollector {
            onStreamFinished: {
                const parts = text.split("---")
                const devs = (parts[0] || "").trim().split("\n")
                const wifiLines = (parts[1] || "").trim().split("\n")
                let ethUp = false
                let wifiUp = false
                for (const d of devs) {
                    const cols = d.split(":")
                    if (cols[1] === "connected") {
                        if (cols[0] === "ethernet") ethUp = true
                        if (cols[0] === "wifi") wifiUp = true
                    }
                }
                if (wifiUp) {
                    let sig = 60
                    for (const wl of wifiLines) {
                        if (wl.startsWith("*:")) {
                            const s = parseInt(wl.split(":")[1], 10)
                            if (!isNaN(s)) sig = s
                            break
                        }
                    }
                    bar.netConnected = true
                    if (sig >= 75) bar.netIcon = "󰢾"
                    else if (sig >= 50) bar.netIcon = "󰢽"
                    else if (sig >= 25) bar.netIcon = "󰢼"
                    else bar.netIcon = "󰢿"
                } else if (ethUp) {
                    bar.netConnected = true
                    bar.netIcon = "󰈀"
                } else {
                    bar.netConnected = false
                    bar.netIcon = "󰒢"
                }
            }
        }
    }

    Timer {
        interval: 5000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            if (!netPoll.running) netPoll.running = true
        }
    }

    readonly property var bat: UPower.displayDevice
    readonly property bool hasBattery: bat && bat.isLaptopBattery && bat.isPresent
    readonly property int batPct: hasBattery ? Math.round(bat.percentage * 100) : 0
    readonly property bool batCharging: hasBattery && bat.state === UPowerDeviceState.Charging
    readonly property bool batFull: hasBattery && bat.state === UPowerDeviceState.FullyCharged
    readonly property string batIcon: {
        if (batCharging) return "󰂄"
        if (batFull) return "󰚥"
        const icons = ["󰁺", "󰁻", "󰁼", "󰁽", "󰁾", "󰁿", "󰂀", "󰂁", "󰂂", "󰁹"]
        return icons[Math.max(0, Math.min(icons.length - 1, Math.floor(batPct / 10)))]
    }
    readonly property color batColor: {
        if (batCharging || batFull) return Theme.textDim
        if (batPct <= 15) return Theme.danger
        if (batPct <= 30) return Theme.warning
        return Theme.textDim
    }

    readonly property var sortedWorkspaces: {
        const list = Array.from(Hyprland.workspaces.values)
        list.sort((a, b) => a.id - b.id)
        return list.filter(w => w.id > 0)
    }

    function updateAnchor(name, item) {
        if (!item || !barRoot) return
        const pt = item.mapToItem(barRoot, item.width / 2, 0)
        ShellState.setAnchorX(name, pt.x)
    }

    function syncAllAnchors() {
        updateAnchor("calendar", clockBtn)
        updateAnchor("keybindings", kbBtn)
        updateAnchor("spotifast", mprisBtn)
        updateAnchor("bluetooth", btBtn)
        updateAnchor("wifi", netBtn)
        updateAnchor("notifications", notifBtn)
        updateAnchor("power", powerBtn)
    }

    // Main root item for coordinate mapping
    Item {
        id: barRoot
        anchors.fill: parent
        onWidthChanged: {
            if (width > 0) {
                ShellState.screenWidth = width
                Qt.callLater(bar.syncAllAnchors)
            }
        }
        Component.onCompleted: Qt.callLater(bar.syncAllAnchors)

    // Bottom separator line
    Rectangle {
        anchors {
            left: parent.left
            right: parent.right
            bottom: parent.bottom
        }
        height: 1
        color: Theme.borderSubtle
        z: 10
    }

    // Reusable vertical divider component
    component BarDivider: Item {
        width: 9
        height: bar.height
        Rectangle {
            anchors.centerIn: parent
            width: 1
            height: 12
            color: Theme.borderSubtle
        }
    }

    // LEFT: Workspaces
    Row {
        anchors {
            left: parent.left
            top: parent.top
            bottom: parent.bottom
            leftMargin: 4
        }
        spacing: 2

        Repeater {
            model: bar.sortedWorkspaces
            delegate: Rectangle {
                required property var modelData
                readonly property bool isActive: modelData.focused || modelData.active
                width: Math.max(30, wsLabel.implicitWidth + 18)
                height: bar.height
                color: isActive ? "#141b24" : (wsMouse.containsMouse ? Theme.surface : "transparent")
                Behavior on color { ColorAnimation { duration: Theme.animFast } }

                Rectangle {
                    anchors {
                        left: parent.left
                        right: parent.right
                        bottom: parent.bottom
                        leftMargin: 4
                        rightMargin: 4
                    }
                    height: 2
                    color: Theme.accent
                    opacity: isActive ? 1.0 : 0.0
                    Behavior on opacity { NumberAnimation { duration: Theme.animNormal; easing.type: Easing.OutCubic } }
                }

                Text {
                    id: wsLabel
                    anchors.centerIn: parent
                    text: modelData.name
                    color: modelData.urgent ? Theme.danger
                        : (isActive ? Theme.accent
                            : (wsMouse.containsMouse ? Theme.text : Theme.muted))
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSize
                    font.bold: isActive
                    Behavior on color { ColorAnimation { duration: Theme.animFast } }
                }

                MouseArea {
                    id: wsMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: modelData.activate()
                }
            }
        }
    }

    // CENTER: Clock (hover -> calendar) + Keybindings dot (hover -> keybindings)
    Row {
        id: centerRow
        anchors.centerIn: parent
        height: bar.height
        spacing: 2
        onXChanged: Qt.callLater(bar.syncAllAnchors)
        onWidthChanged: Qt.callLater(bar.syncAllAnchors)

        Rectangle {
            id: clockBtn
            onXChanged: Qt.callLater(() => bar.updateAnchor("calendar", clockBtn))
            onWidthChanged: Qt.callLater(() => bar.updateAnchor("calendar", clockBtn))
            readonly property bool hot: clockHover.hovered || ShellState.activePanel === "calendar"
            width: clockLbl.implicitWidth + 22
            height: bar.height
            color: hot ? Theme.surface : "transparent"
            Behavior on color { ColorAnimation { duration: Theme.animFast } }

            Rectangle {
                anchors { left: parent.left; right: parent.right; bottom: parent.bottom; leftMargin: 6; rightMargin: 6 }
                height: 2
                color: Theme.accent
                opacity: ShellState.activePanel === "calendar" ? 0.9 : 0.0
                Behavior on opacity { NumberAnimation { duration: Theme.animFast } }
            }

            Text {
                id: clockLbl
                anchors.centerIn: parent
                text: bar.clockText
                color: parent.hot ? Theme.accent : Theme.text
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSize
                font.bold: true
                Behavior on color { ColorAnimation { duration: Theme.animFast } }
            }

            HoverHandler {
                id: clockHover
                cursorShape: Qt.PointingHandCursor
                onHoveredChanged: {
                    if (hovered) {
                        bar.updateAnchor("calendar", clockBtn)
                        ShellState.enterTrigger("calendar")
                    } else ShellState.leaveTrigger("calendar")
                }
            }

            TapHandler {
                onTapped: {
                    bar.updateAnchor("calendar", clockBtn)
                    ShellState.toggle("calendar")
                }
            }
        }

        Rectangle {
            id: kbBtn
            onXChanged: Qt.callLater(() => bar.updateAnchor("keybindings", kbBtn))
            onWidthChanged: Qt.callLater(() => bar.updateAnchor("keybindings", kbBtn))
            readonly property bool hot: kbHover.hovered || ShellState.activePanel === "keybindings"
            width: 24
            height: bar.height
            color: hot ? Theme.surface : "transparent"
            Behavior on color { ColorAnimation { duration: Theme.animFast } }

            Rectangle {
                anchors { left: parent.left; right: parent.right; bottom: parent.bottom; leftMargin: 5; rightMargin: 5 }
                height: 2
                color: Theme.accent
                opacity: ShellState.activePanel === "keybindings" ? 0.9 : 0.0
                Behavior on opacity { NumberAnimation { duration: Theme.animFast } }
            }

            Text {
                anchors.centerIn: parent
                text: "●"
                color: parent.hot ? Theme.accent : Theme.textDim
                font.family: Theme.fontFamily
                font.pixelSize: 9
                Behavior on color { ColorAnimation { duration: Theme.animFast } }
            }

            HoverHandler {
                id: kbHover
                cursorShape: Qt.PointingHandCursor
                onHoveredChanged: {
                    if (hovered) {
                        bar.updateAnchor("keybindings", kbBtn)
                        ShellState.enterTrigger("keybindings")
                    } else ShellState.leaveTrigger("keybindings")
                }
            }

            TapHandler {
                onTapped: {
                    bar.updateAnchor("keybindings", kbBtn)
                    ShellState.toggle("keybindings")
                }
            }
        }
    }

    // RIGHT: Audio | MPRIS | Tray | Network | Battery | Notifications | Power
    Row {
        id: rightRow
        anchors {
            right: parent.right
            top: parent.top
            bottom: parent.bottom
            rightMargin: 4
        }
        spacing: 0
        onXChanged: Qt.callLater(bar.syncAllAnchors)
        onWidthChanged: Qt.callLater(bar.syncAllAnchors)

        // Audio (PipeWire)
        Rectangle {
            width: volRow.implicitWidth + 16
            height: bar.height
            color: volMouse.containsMouse ? Theme.surface : "transparent"
            Behavior on color { ColorAnimation { duration: Theme.animFast } }

            Row {
                id: volRow
                anchors.centerIn: parent
                spacing: 5

                Text {
                    text: bar.audioMuted ? "󰖁" : "󰕾"
                    color: bar.audioMuted ? Theme.muted : (volMouse.containsMouse ? Theme.accent : Theme.textDim)
                    font.family: Theme.fontFamily
                    font.pixelSize: 14
                    anchors.verticalCenter: parent.verticalCenter
                    Behavior on color { ColorAnimation { duration: Theme.animFast } }
                }

                Text {
                    visible: !bar.audioMuted
                    text: bar.volumePct + "%"
                    color: volMouse.containsMouse ? Theme.text : Theme.textDim
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSize
                    anchors.verticalCenter: parent.verticalCenter
                    Behavior on color { ColorAnimation { duration: Theme.animFast } }
                }
            }

            MouseArea {
                id: volMouse
                anchors.fill: parent
                hoverEnabled: true
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                cursorShape: Qt.PointingHandCursor
                onClicked: (mouse) => {
                    if (mouse.button === Qt.RightButton) {
                        if (bar.audioSink && bar.audioSink.audio) {
                            bar.audioSink.audio.muted = !bar.audioSink.audio.muted
                        }
                    } else {
                        Quickshell.execDetached(["pavucontrol"])
                    }
                }
                onWheel: (wheel) => {
                    if (bar.audioSink && bar.audioSink.audio) {
                        const delta = wheel.angleDelta.y > 0 ? 0.05 : -0.05
                        bar.audioSink.audio.volume = Math.max(0, Math.min(1.0, bar.audioSink.audio.volume + delta))
                    }
                }
            }
        }

        // MPRIS (Spotifast) — hover -> spotifast popover
        Rectangle {
            id: mprisBtn
            visible: bar.spotifastPlayer !== null
            onXChanged: Qt.callLater(bar.syncAllAnchors)
            readonly property bool hot: mprisHover.hovered || ShellState.activePanel === "spotifast"
            width: 30
            height: bar.height
            color: hot ? Theme.surface : "transparent"
            Behavior on color { ColorAnimation { duration: Theme.animFast } }

            Rectangle {
                anchors { left: parent.left; right: parent.right; bottom: parent.bottom; leftMargin: 5; rightMargin: 5 }
                height: 2
                color: bar.isSpotifyPlayer ? Theme.green : Theme.accent
                opacity: ShellState.activePanel === "spotifast" ? 0.9 : 0.0
                Behavior on opacity { NumberAnimation { duration: Theme.animFast } }
            }

            Text {
                anchors.centerIn: parent
                text: bar.isSpotifyPlayer ? "󰓇" : "󰎈"
                color: parent.hot ? Theme.blue
                    : (bar.spotifastPlayer && bar.spotifastPlayer.isPlaying
                        ? (bar.isSpotifyPlayer ? Theme.green : Theme.accent)
                        : "#565f89")
                font.family: Theme.fontFamily
                font.pixelSize: 14
                Behavior on color { ColorAnimation { duration: Theme.animFast } }
            }

            HoverHandler {
                id: mprisHover
                cursorShape: Qt.PointingHandCursor
                onHoveredChanged: {
                    if (hovered) {
                        bar.updateAnchor("spotifast", mprisBtn)
                        ShellState.enterTrigger("spotifast")
                    } else ShellState.leaveTrigger("spotifast")
                }
            }

            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
                cursorShape: Qt.PointingHandCursor
                onClicked: (mouse) => {
                    if (mouse.button === Qt.MiddleButton && bar.spotifastPlayer) {
                        bar.spotifastPlayer.togglePlaying()
                    } else if (mouse.button === Qt.RightButton && bar.spotifastPlayer) {
                        bar.spotifastPlayer.next()
                    } else {
                        bar.updateAnchor("spotifast", mprisBtn)
                        ShellState.toggle("spotifast")
                    }
                }
                onWheel: (wheel) => {
                    if (bar.spotifastPlayer && bar.spotifastPlayer.volumeSupported) {
                        const delta = wheel.angleDelta.y > 0 ? 0.05 : -0.05
                        bar.spotifastPlayer.volume = Math.max(0, Math.min(1.0, bar.spotifastPlayer.volume + delta))
                    }
                }
            }
        }

        BarDivider { visible: trayRow.visible }

        // SystemTray
        Row {
            id: trayRow
            readonly property var items: SystemTray.items.values.filter(item => {
                const id = (item.id || "").toLowerCase()
                const title = (item.title || "").toLowerCase()
                return id !== "spotifast" && title !== "spotifast"
                    && id.indexOf("blueman") === -1 && title.indexOf("blueman") === -1
            })
            visible: items.length > 0
            height: bar.height
            leftPadding: 4
            rightPadding: 4
            spacing: 8

            Repeater {
                model: trayRow.items
                delegate: Item {
                    required property var modelData
                    width: 15
                    height: bar.height

                    QsMenuAnchor {
                        id: trayMenu
                        menu: modelData.menu
                        anchor.window: bar
                        anchor.item: trayIcon
                    }

                    IconImage {
                        id: trayIcon
                        anchors.centerIn: parent
                        implicitSize: 14
                        source: modelData.icon
                    }

                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.LeftButton | Qt.RightButton
                        cursorShape: Qt.PointingHandCursor
                        onClicked: (mouse) => {
                            if (mouse.button === Qt.RightButton || modelData.onlyMenu) {
                                if (modelData.hasMenu) trayMenu.open()
                            } else {
                                modelData.activate()
                            }
                        }
                    }
                }
            }
        }

        BarDivider {}

        // Bluetooth (native monochrome icon) — hover -> bluetooth popover
        Rectangle {
            id: btBtn
            visible: Bluetooth.defaultAdapter !== null
            readonly property var adapter: Bluetooth.defaultAdapter
            readonly property bool btEnabled: adapter ? adapter.enabled : false
            readonly property bool btConnected: {
                if (!btEnabled) return false
                const devs = Bluetooth.devices.values
                for (let i = 0; i < devs.length; i++) {
                    if (devs[i].connected) return true
                }
                return false
            }
            readonly property bool hot: btHover.hovered || ShellState.activePanel === "bluetooth"
            onXChanged: Qt.callLater(() => bar.updateAnchor("bluetooth", btBtn))
            onWidthChanged: Qt.callLater(() => bar.updateAnchor("bluetooth", btBtn))
            width: 30
            height: bar.height
            color: hot ? Theme.surface : "transparent"
            Behavior on color { ColorAnimation { duration: Theme.animFast } }

            Rectangle {
                anchors { left: parent.left; right: parent.right; bottom: parent.bottom; leftMargin: 5; rightMargin: 5 }
                height: 2
                color: Theme.accent
                opacity: ShellState.activePanel === "bluetooth" ? 0.9 : 0.0
                Behavior on opacity { NumberAnimation { duration: Theme.animFast } }
            }

            Text {
                anchors.centerIn: parent
                text: btBtn.btConnected ? "󰂱" : (btBtn.btEnabled ? "󰂯" : "󰂲")
                color: btBtn.btConnected || btBtn.hot ? Theme.accent : (btBtn.btEnabled ? Theme.textDim : Theme.muted)
                font.family: Theme.fontFamily
                font.pixelSize: 14
                Behavior on color { ColorAnimation { duration: Theme.animFast } }
            }

            HoverHandler {
                id: btHover
                cursorShape: Qt.PointingHandCursor
                onHoveredChanged: {
                    if (hovered) {
                        bar.updateAnchor("bluetooth", btBtn)
                        ShellState.enterTrigger("bluetooth")
                    } else ShellState.leaveTrigger("bluetooth")
                }
            }

            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                cursorShape: Qt.PointingHandCursor
                onClicked: (mouse) => {
                    if (mouse.button === Qt.RightButton) {
                        if (btBtn.adapter) btBtn.adapter.enabled = !btBtn.adapter.enabled
                    } else {
                        bar.updateAnchor("bluetooth", btBtn)
                        ShellState.toggle("bluetooth")
                    }
                }
            }
        }

        // Network — hover -> wifi popover
        Rectangle {
            id: netBtn
            onXChanged: Qt.callLater(() => bar.updateAnchor("wifi", netBtn))
            onWidthChanged: Qt.callLater(() => bar.updateAnchor("wifi", netBtn))
            readonly property bool hot: netHover.hovered || ShellState.activePanel === "wifi"
            width: 30
            height: bar.height
            color: hot ? Theme.surface : "transparent"
            Behavior on color { ColorAnimation { duration: Theme.animFast } }

            Rectangle {
                anchors { left: parent.left; right: parent.right; bottom: parent.bottom; leftMargin: 5; rightMargin: 5 }
                height: 2
                color: Theme.accent
                opacity: ShellState.activePanel === "wifi" ? 0.9 : 0.0
                Behavior on opacity { NumberAnimation { duration: Theme.animFast } }
            }

            Text {
                anchors.centerIn: parent
                text: bar.netIcon
                color: bar.netConnected ? (parent.hot ? Theme.accent : Theme.textDim) : Theme.muted
                font.family: Theme.fontFamily
                font.pixelSize: 14
                Behavior on color { ColorAnimation { duration: Theme.animFast } }
            }

            HoverHandler {
                id: netHover
                cursorShape: Qt.PointingHandCursor
                onHoveredChanged: {
                    if (hovered) {
                        bar.updateAnchor("wifi", netBtn)
                        ShellState.enterTrigger("wifi")
                    } else ShellState.leaveTrigger("wifi")
                }
            }

            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                cursorShape: Qt.PointingHandCursor
                onClicked: (mouse) => {
                    if (mouse.button === Qt.RightButton) {
                        Quickshell.execDetached(["nm-connection-editor"])
                    } else {
                        bar.updateAnchor("wifi", netBtn)
                        ShellState.toggle("wifi")
                    }
                }
            }
        }

        // Battery
        Rectangle {
            visible: bar.hasBattery
            width: batRow.implicitWidth + 14
            height: bar.height
            color: "transparent"

            Row {
                id: batRow
                anchors.centerIn: parent
                spacing: 5

                Text {
                    text: bar.batIcon
                    color: bar.batColor
                    font.family: Theme.fontFamily
                    font.pixelSize: 14
                    anchors.verticalCenter: parent.verticalCenter
                }

                Text {
                    text: bar.batPct + "%"
                    color: bar.batColor
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSize
                    anchors.verticalCenter: parent.verticalCenter
                }
            }
        }

        // Notifications — hover -> control center
        Rectangle {
            id: notifBtn
            onXChanged: Qt.callLater(() => bar.updateAnchor("notifications", notifBtn))
            onWidthChanged: Qt.callLater(() => bar.updateAnchor("notifications", notifBtn))
            readonly property bool hot: notifHover.hovered || ShellState.activePanel === "notifications"
            width: notifRow.implicitWidth + 16
            height: bar.height
            color: hot ? Theme.surface : "transparent"
            Behavior on color { ColorAnimation { duration: Theme.animFast } }

            Rectangle {
                anchors { left: parent.left; right: parent.right; bottom: parent.bottom; leftMargin: 5; rightMargin: 5 }
                height: 2
                color: Theme.accent
                opacity: ShellState.activePanel === "notifications" ? 0.9 : 0.0
                Behavior on opacity { NumberAnimation { duration: Theme.animFast } }
            }

            Row {
                id: notifRow
                anchors.centerIn: parent
                spacing: 4

                Text {
                    text: ShellState.dnd ? "󰂛" : (ShellState.unreadNotifications > 0 ? "󰂞" : "󰂚")
                    color: ShellState.dnd ? Theme.muted
                        : (ShellState.unreadNotifications > 0 || parent.parent.hot ? Theme.accent : Theme.textDim)
                    font.family: Theme.fontFamily
                    font.pixelSize: 13
                    anchors.verticalCenter: parent.verticalCenter
                    Behavior on color { ColorAnimation { duration: Theme.animFast } }
                }

                Text {
                    visible: ShellState.unreadNotifications > 0 && !ShellState.dnd
                    text: ShellState.unreadNotifications
                    color: Theme.accent
                    font.family: Theme.fontFamily
                    font.pixelSize: 10
                    font.bold: true
                    anchors.verticalCenter: parent.verticalCenter
                }
            }

            HoverHandler {
                id: notifHover
                cursorShape: Qt.PointingHandCursor
                onHoveredChanged: {
                    if (hovered) {
                        bar.updateAnchor("notifications", notifBtn)
                        ShellState.enterTrigger("notifications")
                    } else ShellState.leaveTrigger("notifications")
                }
            }

            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                cursorShape: Qt.PointingHandCursor
                onClicked: (mouse) => {
                    if (mouse.button === Qt.RightButton) {
                        ShellState.dnd = !ShellState.dnd
                    } else {
                        bar.updateAnchor("notifications", notifBtn)
                        ShellState.toggle("notifications")
                    }
                }
            }
        }

        BarDivider {}

        // Power button — hover -> power menu
        Rectangle {
            id: powerBtn
            onXChanged: Qt.callLater(() => bar.updateAnchor("power", powerBtn))
            onWidthChanged: Qt.callLater(() => bar.updateAnchor("power", powerBtn))
            readonly property bool hot: powerHover.hovered || ShellState.activePanel === "power"
            width: 34
            height: bar.height
            color: hot ? Theme.surface : "transparent"
            Behavior on color { ColorAnimation { duration: Theme.animFast } }

            Rectangle {
                anchors { left: parent.left; right: parent.right; bottom: parent.bottom; leftMargin: 5; rightMargin: 5 }
                height: 2
                color: Theme.danger
                opacity: ShellState.activePanel === "power" ? 0.9 : 0.0
                Behavior on opacity { NumberAnimation { duration: Theme.animFast } }
            }

            Text {
                anchors.centerIn: parent
                text: "󰐥"
                color: parent.hot ? Theme.danger : Theme.textDim
                font.family: Theme.fontFamily
                font.pixelSize: 14
                Behavior on color { ColorAnimation { duration: Theme.animFast } }
            }

            HoverHandler {
                id: powerHover
                cursorShape: Qt.PointingHandCursor
                onHoveredChanged: {
                    if (hovered) {
                        bar.updateAnchor("power", powerBtn)
                        ShellState.enterTrigger("power")
                    } else ShellState.leaveTrigger("power")
                }
            }

            TapHandler {
                onTapped: {
                    bar.updateAnchor("power", powerBtn)
                    ShellState.toggle("power")
                }
            }
        }
    }
    }
}
