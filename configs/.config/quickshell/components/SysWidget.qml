import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower
import Quickshell.Wayland
import ".."

Item {
    id: root

    property bool pillHovered: false
    property bool cardHovered: false
    property bool expanded: false

    property int cpuPct: 0
    property int ramPct: 0
    property string ramUsed: "0.0"
    property string ramTotal: "0.0"
    property int tempC: 0
    property real rxBps: 0
    property real txBps: 0
    property int diskPct: 0
    property string diskUsed: ""
    property string diskTotal: ""
    property string uptimeStr: ""
    property string hostName: ""
    property string fanRpm: ""
    property string gpuName: ""
    property string gpuPct: ""
    property string gpuTemp: ""
    property string gpuMem: ""

    readonly property var bat: UPower.displayDevice
    readonly property bool hasBattery: bat && bat.isLaptopBattery && bat.isPresent

    function fmtSpeed(bps) {
        if (bps >= 1048576) return (bps / 1048576).toFixed(1) + " MB/s"
        if (bps >= 1024) return (bps / 1024).toFixed(0) + " KB/s"
        return Math.round(bps) + " B/s"
    }

    function pctColor(p) {
        if (p >= 85) return Theme.danger
        if (p >= 65) return Theme.warning
        return Theme.accent
    }

    Timer {
        id: openTimer
        interval: 110
        repeat: false
        onTriggered: {
            if (root.pillHovered) root.expanded = true
        }
    }

    Timer {
        id: closeTimer
        interval: 220
        repeat: false
        onTriggered: {
            if (!root.pillHovered && !root.cardHovered) root.expanded = false
        }
    }

    onPillHoveredChanged: {
        if (pillHovered) {
            closeTimer.stop()
            if (!expanded) openTimer.restart()
        } else {
            openTimer.stop()
            if (!cardHovered) closeTimer.restart()
        }
    }

    onCardHoveredChanged: {
        if (cardHovered) {
            closeTimer.stop()
        } else if (!pillHovered) {
            closeTimer.restart()
        }
    }

    Process {
        id: metricsProc
        command: [Quickshell.shellDir + "/scripts/metrics.sh", root.expanded ? "1" : "0"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const d = JSON.parse(text.trim())
                    root.cpuPct = d.cpu || 0
                    root.ramPct = d.ram || 0
                    root.ramUsed = d.ramUsed || "0.0"
                    root.ramTotal = d.ramTotal || "0.0"
                    root.tempC = d.temp || 0
                    root.rxBps = d.rx || 0
                    root.txBps = d.tx || 0
                    if (root.expanded || d.host) {
                        root.diskPct = d.disk || 0
                        root.diskUsed = d.diskUsed || ""
                        root.diskTotal = d.diskTotal || ""
                        root.uptimeStr = d.uptime || ""
                        root.hostName = d.host || ""
                        root.fanRpm = d.fan || ""
                        root.gpuName = d.gpuName || ""
                        root.gpuPct = d.gpuPct || ""
                        root.gpuTemp = d.gpuTemp || ""
                        root.gpuMem = d.gpuMem || ""
                    }
                } catch (e) {}
            }
        }
    }

    Timer {
        interval: 2000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            if (!metricsProc.running) {
                metricsProc.command = [Quickshell.shellDir + "/scripts/metrics.sh", root.expanded ? "1" : "0"]
                metricsProc.running = true
            }
        }
    }

    onExpandedChanged: {
        if (expanded && !metricsProc.running) {
            metricsProc.command = [Quickshell.shellDir + "/scripts/metrics.sh", "1"]
            metricsProc.running = true
        }
    }

    // 1. Fixed compact pill (never resizes)
    PanelWindow {
        id: pillWin
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.namespace: "qs-syswidget"

        anchors {
            bottom: true
            right: true
        }
        margins {
            bottom: 0
            right: 0
        }

        implicitWidth: compactBar.implicitWidth
        implicitHeight: 30

        Rectangle {
            anchors.fill: parent
            topLeftRadius: Theme.cardRadius
            topRightRadius: 0
            bottomLeftRadius: 0
            bottomRightRadius: 0
            color: root.pillHovered || root.expanded ? Theme.surface : Theme.cardBg
            border.width: 1
            border.color: Theme.border
            Behavior on color { ColorAnimation { duration: Theme.animFast } }

            Row {
                id: compactBar
                anchors.centerIn: parent
                leftPadding: 8
                rightPadding: 8
                spacing: 6

                Item {
                    width: 48
                    height: 30
                    Row {
                        anchors.centerIn: parent
                        spacing: 3
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: ""
                            color: root.pctColor(root.cpuPct)
                            font.family: Theme.fontFamily
                            font.pixelSize: 13
                        }
                        Text {
                            width: 24
                            horizontalAlignment: Text.AlignRight
                            anchors.verticalCenter: parent.verticalCenter
                            text: root.cpuPct + "%"
                            color: root.pctColor(root.cpuPct)
                            font.family: Theme.fontFamily
                            font.pixelSize: 12
                        }
                    }
                }

                Item {
                    width: 48
                    height: 30
                    Row {
                        anchors.centerIn: parent
                        spacing: 3
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: ""
                            color: root.pctColor(root.ramPct)
                            font.family: Theme.fontFamily
                            font.pixelSize: 13
                        }
                        Text {
                            width: 24
                            horizontalAlignment: Text.AlignRight
                            anchors.verticalCenter: parent.verticalCenter
                            text: root.ramPct + "%"
                            color: root.pctColor(root.ramPct)
                            font.family: Theme.fontFamily
                            font.pixelSize: 12
                        }
                    }
                }

                Item {
                    width: 50
                    height: 30
                    Row {
                        anchors.centerIn: parent
                        spacing: 3
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: ""
                            color: root.tempC >= 80 ? Theme.danger : (root.tempC >= 65 ? Theme.warning : Theme.textDim)
                            font.family: Theme.fontFamily
                            font.pixelSize: 13
                        }
                        Text {
                            width: 28
                            horizontalAlignment: Text.AlignRight
                            anchors.verticalCenter: parent.verticalCenter
                            text: root.tempC + "°C"
                            color: root.tempC >= 80 ? Theme.danger : (root.tempC >= 65 ? Theme.warning : Theme.textDim)
                            font.family: Theme.fontFamily
                            font.pixelSize: 12
                        }
                    }
                }
            }

            HoverHandler {
                cursorShape: Qt.PointingHandCursor
                onHoveredChanged: root.pillHovered = hovered
            }
        }
    }

    // 2. Separate floating overlay popover (same style/animation as TopBar popovers)
    PanelWindow {
        id: popWin
        visible: root.expanded || cardWrap.opacity > 0.01
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "qs-syswidget-popover"

        readonly property int bottomGap: 6

        anchors {
            bottom: true
            right: true
        }
        margins {
            bottom: 30 // exact top edge of the compact pill (0 + 30)
            right: 6
        }

        implicitWidth: 316
        implicitHeight: cardFrame.height + popWin.bottomGap + 6

        Item {
            id: hoverBridge
            anchors.fill: parent

            HoverHandler {
                onHoveredChanged: root.cardHovered = hovered
            }

            Item {
                id: cardWrap
                x: 2
                width: cardFrame.width
                height: cardFrame.height
                y: root.expanded ? 4 : 10
                opacity: root.expanded ? 1.0 : 0.0
                scale: root.expanded ? 1.0 : 0.98
                transformOrigin: Item.BottomRight

                Behavior on opacity {
                    NumberAnimation {
                        duration: root.expanded ? Theme.animNormal : Theme.animFast
                        easing.type: Easing.OutCubic
                    }
                }
                Behavior on y {
                    NumberAnimation {
                        duration: Theme.animNormal
                        easing.type: Easing.OutCubic
                    }
                }
                Behavior on scale {
                    NumberAnimation {
                        duration: Theme.animNormal
                        easing.type: Easing.OutCubic
                    }
                }

                Rectangle {
                    id: cardFrame
                    width: 312
                    height: expandedCol.implicitHeight + 24
                    radius: Theme.cardRadius
                    color: Theme.cardBg
                    border.width: 1
                    border.color: Theme.border
                    clip: true

                    Column {
                        id: expandedCol
                        anchors {
                            top: parent.top
                            left: parent.left
                            right: parent.right
                            topMargin: 12
                            leftMargin: 12
                            rightMargin: 12
                        }
                        spacing: 7

                        // Header
                        Item {
                            width: parent.width
                            height: 18
                            Text {
                                anchors.left: parent.left
                                text: root.hostName || "system"
                                color: Theme.accent
                                font.family: Theme.fontFamily
                                font.pixelSize: 13
                                font.bold: true
                            }
                            Text {
                                anchors.right: parent.right
                                text: "up " + (root.uptimeStr || "—")
                                color: Theme.muted
                                font.family: Theme.fontFamily
                                font.pixelSize: 11
                            }
                        }

                        Rectangle { width: parent.width; height: 1; color: Theme.borderSubtle }

                        // CPU bar
                        Column {
                            width: parent.width
                            spacing: 3
                            Item {
                                width: parent.width; height: 17
                                Text { anchors.left: parent.left; text: "  CPU"; color: Theme.textDim; font.family: Theme.fontFamily; font.pixelSize: 12 }
                                Text { anchors.right: parent.right; text: root.cpuPct + "%"; color: root.pctColor(root.cpuPct); font.family: Theme.fontFamily; font.pixelSize: 12 }
                            }
                            Rectangle {
                                width: parent.width; height: 4; radius: 2; color: Theme.surface
                                Rectangle {
                                    width: parent.width * Math.min(1, root.cpuPct / 100); height: 4; radius: 2; color: root.pctColor(root.cpuPct)
                                    Behavior on width { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
                                }
                            }
                        }

                        // RAM bar
                        Column {
                            width: parent.width
                            spacing: 3
                            Item {
                                width: parent.width; height: 17
                                Text { anchors.left: parent.left; text: "  RAM"; color: Theme.textDim; font.family: Theme.fontFamily; font.pixelSize: 12 }
                                Text { anchors.right: parent.right; text: root.ramUsed + "/" + root.ramTotal + "G (" + root.ramPct + "%)"; color: root.pctColor(root.ramPct); font.family: Theme.fontFamily; font.pixelSize: 12 }
                            }
                            Rectangle {
                                width: parent.width; height: 4; radius: 2; color: Theme.surface
                                Rectangle {
                                    width: parent.width * Math.min(1, root.ramPct / 100); height: 4; radius: 2; color: root.pctColor(root.ramPct)
                                    Behavior on width { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
                                }
                            }
                        }

                        // Disk bar
                        Column {
                            visible: root.diskTotal !== ""
                            width: parent.width
                            spacing: 3
                            Item {
                                width: parent.width; height: 17
                                Text { anchors.left: parent.left; text: "󰋊  Disk"; color: Theme.textDim; font.family: Theme.fontFamily; font.pixelSize: 12 }
                                Text { anchors.right: parent.right; text: root.diskUsed + "/" + root.diskTotal + " (" + root.diskPct + "%)"; color: root.pctColor(root.diskPct); font.family: Theme.fontFamily; font.pixelSize: 12 }
                            }
                            Rectangle {
                                width: parent.width; height: 4; radius: 2; color: Theme.surface
                                Rectangle {
                                    width: parent.width * Math.min(1, root.diskPct / 100); height: 4; radius: 2; color: root.pctColor(root.diskPct)
                                    Behavior on width { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
                                }
                            }
                        }

                        Rectangle { width: parent.width; height: 1; color: Theme.borderSubtle }

                        // Temp & Fan
                        Item {
                            width: parent.width; height: 17
                            Text { anchors.left: parent.left; text: "  " + root.tempC + "°C"; color: root.tempC >= 80 ? Theme.danger : Theme.textDim; font.family: Theme.fontFamily; font.pixelSize: 12 }
                            Text { visible: root.fanRpm !== ""; anchors.right: parent.right; text: "󰈐 " + root.fanRpm + " rpm"; color: Theme.muted; font.family: Theme.fontFamily; font.pixelSize: 12 }
                        }

                        // Network
                        Item {
                            width: parent.width; height: 17
                            Text { anchors.left: parent.left; text: "󰇚 " + root.fmtSpeed(root.rxBps); color: Theme.green; font.family: Theme.fontFamily; font.pixelSize: 12 }
                            Text { anchors.right: parent.right; text: "󰕒 " + root.fmtSpeed(root.txBps); color: Theme.blue; font.family: Theme.fontFamily; font.pixelSize: 12 }
                        }

                        // GPU NVIDIA
                        Item {
                            visible: root.gpuName !== ""
                            width: parent.width; height: 17
                            Text { anchors.left: parent.left; width: 120; elide: Text.ElideRight; text: "󰢮 " + root.gpuName; color: Theme.textDim; font.family: Theme.fontFamily; font.pixelSize: 12 }
                            Text { anchors.right: parent.right; text: root.gpuPct + "% · " + root.gpuTemp + "°C · " + root.gpuMem; color: Theme.muted; font.family: Theme.fontFamily; font.pixelSize: 11 }
                        }

                        // Battery
                        Item {
                            visible: root.hasBattery
                            width: parent.width; height: 17
                            Text { anchors.left: parent.left; text: "󰁹  Battery"; color: Theme.textDim; font.family: Theme.fontFamily; font.pixelSize: 12 }
                            Text { anchors.right: parent.right; text: root.hasBattery ? (Math.round(root.bat.percentage * 100) + "%") : ""; color: Theme.accent; font.family: Theme.fontFamily; font.pixelSize: 12 }
                        }
                    }
                }
            }
        }
    }
}
