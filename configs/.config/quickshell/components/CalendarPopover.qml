import QtQuick
import ".."

HoverPopover {
    id: root
    panelName: "calendar"
    alignRight: false

    readonly property var weekdays: ["Segunda-feira", "Terça-feira", "Quarta-feira", "Quinta-feira", "Sexta-feira", "Sábado", "Domingo"]
    readonly property var weekdaysShort: ["Seg", "Ter", "Qua", "Qui", "Sex", "Sáb", "Dom"]
    readonly property var months: ["janeiro", "fevereiro", "março", "abril", "maio", "junho", "julho", "agosto", "setembro", "outubro", "novembro", "dezembro"]

    property date today: new Date()
    property int viewYear: today.getFullYear()
    property int viewMonth: today.getMonth()
    property int selectedDay: today.getDate()
    property int selectedMonth: today.getMonth()
    property int selectedYear: today.getFullYear()

    function goToday() {
        const now = new Date()
        today = now
        viewYear = now.getFullYear()
        viewMonth = now.getMonth()
        selectedDay = now.getDate()
        selectedMonth = now.getMonth()
        selectedYear = now.getFullYear()
    }

    function shiftMonth(delta) {
        let m = viewMonth + delta
        let y = viewYear
        if (m < 0) { m = 11; y -= 1 }
        if (m > 11) { m = 0; y += 1 }
        viewMonth = m
        viewYear = y
    }

    function buildDays(year, month) {
        const first = new Date(year, month, 1)
        const startOffset = (first.getDay() + 6) % 7
        const daysInMonth = new Date(year, month + 1, 0).getDate()
        const daysInPrev = new Date(year, month, 0).getDate()
        const out = []

        for (let i = startOffset - 1; i >= 0; i--) {
            let m = month - 1
            let y = year
            if (m < 0) { m = 11; y -= 1 }
            out.push({ day: daysInPrev - i, month: m, year: y, current: false })
        }
        for (let d = 1; d <= daysInMonth; d++) {
            out.push({ day: d, month: month, year: year, current: true })
        }
        let nextDay = 1
        while (out.length < 42) {
            let m = month + 1
            let y = year
            if (m > 11) { m = 0; y += 1 }
            out.push({ day: nextDay++, month: m, year: y, current: false })
        }
        return out
    }

    onOpened: goToday()

    Item {
        width: 316
        height: mainCol.implicitHeight + 28

        Column {
            id: mainCol
            anchors {
                top: parent.top
                left: parent.left
                right: parent.right
                topMargin: 16
                leftMargin: 14
                rightMargin: 14
            }
            spacing: 10

            // Header
            Item {
                width: mainCol.width
                height: headerLeft.implicitHeight

                Column {
                    id: headerLeft
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 2

                    Text {
                        text: root.weekdays[(root.today.getDay() + 6) % 7]
                        color: Theme.muted
                        font.family: Theme.fontFamily
                        font.pixelSize: 11
                    }

                    Text {
                        text: root.today.getDate() + " de " + root.months[root.today.getMonth()] + " de " + root.today.getFullYear()
                        color: Theme.text
                        font.family: Theme.fontFamily
                        font.pixelSize: 14
                        font.bold: true
                    }
                }

                Rectangle {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    width: todayTxt.implicitWidth + 16
                    height: 24
                    radius: Theme.itemRadius
                    color: todayMouse.containsMouse ? Theme.accent : Theme.surface
                    border.width: 1
                    border.color: todayMouse.containsMouse ? Theme.accent : Theme.border
                    Behavior on color { ColorAnimation { duration: Theme.animFast } }
                    Behavior on border.color { ColorAnimation { duration: Theme.animFast } }

                    Text {
                        id: todayTxt
                        anchors.centerIn: parent
                        text: "Hoje"
                        color: todayMouse.containsMouse ? Theme.bg : Theme.accent
                        font.family: Theme.fontFamily
                        font.pixelSize: 11
                        Behavior on color { ColorAnimation { duration: Theme.animFast } }
                    }

                    MouseArea {
                        id: todayMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.goToday()
                    }
                }
            }

            Rectangle {
                width: mainCol.width
                height: 1
                color: Theme.borderSubtle
            }

            // Month navigation
            Item {
                width: mainCol.width
                height: 26

                Rectangle {
                    width: 26
                    height: 26
                    radius: Theme.itemRadius
                    anchors.left: parent.left
                    color: prevMouse.containsMouse ? Theme.surface : "transparent"
                    Behavior on color { ColorAnimation { duration: Theme.animFast } }

                    Text {
                        anchors.centerIn: parent
                        text: "‹"
                        color: prevMouse.containsMouse ? Theme.accent : Theme.textDim
                        font.family: Theme.fontFamily
                        font.pixelSize: 16
                    }

                    MouseArea {
                        id: prevMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.shiftMonth(-1)
                    }
                }

                Text {
                    anchors.centerIn: parent
                    text: root.months[root.viewMonth].charAt(0).toUpperCase() + root.months[root.viewMonth].slice(1) + " " + root.viewYear
                    color: Theme.text
                    font.family: Theme.fontFamily
                    font.pixelSize: 12
                    font.bold: true
                }

                Rectangle {
                    width: 26
                    height: 26
                    radius: Theme.itemRadius
                    anchors.right: parent.right
                    color: nextMouse.containsMouse ? Theme.surface : "transparent"
                    Behavior on color { ColorAnimation { duration: Theme.animFast } }

                    Text {
                        anchors.centerIn: parent
                        text: "›"
                        color: nextMouse.containsMouse ? Theme.accent : Theme.textDim
                        font.family: Theme.fontFamily
                        font.pixelSize: 16
                    }

                    MouseArea {
                        id: nextMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.shiftMonth(1)
                    }
                }
            }

            // Weekday labels
            Grid {
                width: mainCol.width
                columns: 7
                Repeater {
                    model: root.weekdaysShort
                    delegate: Item {
                        required property string modelData
                        width: Math.floor(mainCol.width / 7)
                        height: 22
                        Text {
                            anchors.centerIn: parent
                            text: modelData
                            color: Theme.muted
                            font.family: Theme.fontFamily
                            font.pixelSize: 10
                        }
                    }
                }
            }

            // Days grid
            Grid {
                width: mainCol.width
                columns: 7
                Repeater {
                    model: root.buildDays(root.viewYear, root.viewMonth)
                    delegate: Rectangle {
                        required property var modelData
                        readonly property bool isToday: modelData.day === root.today.getDate() && modelData.month === root.today.getMonth() && modelData.year === root.today.getFullYear()
                        readonly property bool isSelected: modelData.day === root.selectedDay && modelData.month === root.selectedMonth && modelData.year === root.selectedYear

                        width: Math.floor(mainCol.width / 7)
                        height: 28
                        radius: Theme.itemRadius
                        color: isSelected ? Theme.accent : (dayMouse.containsMouse ? Theme.surface : "transparent")
                        Behavior on color { ColorAnimation { duration: Theme.animFast } }

                        Rectangle {
                            visible: isToday && !isSelected
                            anchors {
                                left: parent.left
                                right: parent.right
                                bottom: parent.bottom
                                leftMargin: 8
                                rightMargin: 8
                            }
                            height: 2
                            radius: 1
                            color: Theme.accent
                        }

                        Text {
                            anchors.centerIn: parent
                            text: modelData.day
                            color: isSelected ? Theme.bg : (isToday ? Theme.accent : (modelData.current ? Theme.textDim : Theme.subtle))
                            font.family: Theme.fontFamily
                            font.pixelSize: 11
                            font.bold: isToday || isSelected
                        }

                        MouseArea {
                            id: dayMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                root.selectedDay = modelData.day
                                root.selectedMonth = modelData.month
                                root.selectedYear = modelData.year
                                if (!modelData.current) {
                                    root.viewMonth = modelData.month
                                    root.viewYear = modelData.year
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
