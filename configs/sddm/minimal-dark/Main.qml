import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Effects

Rectangle {
    id: root
    width: 1920
    height: 1080
    color: "#0d0f12"

    readonly property string fontName: (config && config.fontFamily) ? config.fontFamily : "JetBrainsMono Nerd Font"
    readonly property string bgSource: (config && config.background) ? config.background : "background.png"
    readonly property color bgColor: "#0d0f12"
    readonly property color fgColor: "#e6edf3"
    readonly property color mutedColor: "#8b949e"
    readonly property color borderColor: "#2a2f3a"
    readonly property color accentColor: "#a6e3ff"
    readonly property color errorColor: "#ff7b72"

    property string errorText: ""

    function attemptLogin() {
        var user = (userBox.currentText && userBox.currentText.length > 0)
            ? userBox.currentText
            : ((userModel && userModel.lastUser) ? userModel.lastUser : "")
        var pass = passField.text
        if (user.length === 0) {
            errorText = "Select a user"
            userBox.forceActiveFocus()
            return
        }
        errorText = ""
        sddm.login(user, pass, sessionBox.currentIndex)
    }

    // Background image with soft blur & dark overlay
    Image {
        id: bgImage
        anchors.fill: parent
        source: root.bgSource
        fillMode: Image.PreserveAspectCrop
        smooth: true
        asynchronous: false
        visible: false
    }

    MultiEffect {
        source: bgImage
        anchors.fill: bgImage
        blurEnabled: true
        blur: 0.35
        blurMax: 32
        autoPaddingEnabled: false
    }

    Rectangle {
        anchors.fill: parent
        color: "#0d0f12"
        opacity: 0.62
    }

    // Live clock updater
    Timer {
        interval: 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            var now = new Date()
            clockLabel.text = Qt.formatTime(now, "HH:mm")
            dateLabel.text = Qt.formatDate(now, "dddd, MMMM d")
        }
    }

    // Centered clock + login form
    ColumnLayout {
        anchors.centerIn: parent
        spacing: 12
        width: 300

        Text {
            id: clockLabel
            Layout.alignment: Qt.AlignHCenter
            text: Qt.formatTime(new Date(), "HH:mm")
            color: root.fgColor
            font.family: root.fontName
            font.pixelSize: 60
            font.weight: Font.DemiBold
        }

        Text {
            id: dateLabel
            Layout.alignment: Qt.AlignHCenter
            Layout.bottomMargin: 28
            text: Qt.formatDate(new Date(), "dddd, MMMM d")
            color: "#c9d1d9"
            font.family: root.fontName
            font.pixelSize: 14
        }

        // User profile selector (pre-selected like GDM)
        ComboBox {
            id: userBox
            Layout.fillWidth: true
            Layout.preferredHeight: 42
            Layout.minimumHeight: 42
            Layout.maximumHeight: 42
            model: userModel
            textRole: "name"
            focusPolicy: Qt.ClickFocus
            activeFocusOnTab: true
            currentIndex: (userModel && userModel.lastIndex >= 0 && userModel.lastIndex < userModel.count) ? userModel.lastIndex : 0
            KeyNavigation.tab: passField
            KeyNavigation.down: passField

            contentItem: RowLayout {
                spacing: 10
                Text {
                    text: "󰀄"
                    color: root.accentColor
                    font.family: root.fontName
                    font.pixelSize: 15
                    Layout.leftMargin: 12
                }
                Text {
                    text: userBox.displayText
                    color: root.fgColor
                    font.family: root.fontName
                    font.pixelSize: 13
                    verticalAlignment: Text.AlignVCenter
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                    Layout.rightMargin: 28
                }
            }

            indicator: Text {
                anchors.right: parent.right
                anchors.rightMargin: 12
                anchors.verticalCenter: parent.verticalCenter
                text: "▾"
                color: root.accentColor
                font.family: root.fontName
                font.pixelSize: 12
                visible: userModel && userModel.count > 1
            }

            background: Rectangle {
                color: root.bgColor
                border.width: 1
                border.color: userBox.activeFocus || userBox.hovered || userBox.pressed ? root.accentColor : root.borderColor
                radius: 0
            }

            delegate: ItemDelegate {
                width: userBox.width
                height: 40
                highlighted: userBox.highlightedIndex === index

                contentItem: Text {
                    text: model.name
                    color: highlighted ? root.bgColor : root.fgColor
                    font.family: root.fontName
                    font.pixelSize: 13
                    verticalAlignment: Text.AlignVCenter
                    leftPadding: 12
                    elide: Text.ElideRight
                }

                background: Rectangle {
                    color: highlighted ? root.accentColor : root.bgColor
                }
            }

            popup: Popup {
                y: userBox.height + 2
                width: userBox.width
                implicitHeight: Math.min(contentItem.implicitHeight, 200)
                padding: 1

                contentItem: ListView {
                    clip: true
                    implicitHeight: contentHeight
                    model: userBox.popup.visible ? userBox.delegateModel : null
                    currentIndex: userBox.highlightedIndex
                }

                background: Rectangle {
                    color: root.bgColor
                    border.width: 1
                    border.color: root.accentColor
                    radius: 0
                }
            }
        }

        // Password input
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 42
            Layout.minimumHeight: 42
            Layout.maximumHeight: 42
            color: root.bgColor
            border.width: 1
            border.color: passField.activeFocus ? root.accentColor : root.borderColor
            radius: 0

            TextInput {
                id: passField
                anchors.fill: parent
                anchors.leftMargin: 14
                anchors.rightMargin: 14
                verticalAlignment: TextInput.AlignVCenter
                echoMode: TextInput.Password
                passwordCharacter: "•"
                color: root.fgColor
                selectionColor: root.accentColor
                selectedTextColor: root.bgColor
                font.family: root.fontName
                font.pixelSize: 13
                clip: true
                KeyNavigation.tab: loginBtn
                KeyNavigation.up: userBox
                onAccepted: root.attemptLogin()

                Text {
                    anchors.fill: parent
                    verticalAlignment: Text.AlignVCenter
                    text: "password..."
                    color: root.mutedColor
                    font.family: root.fontName
                    font.pixelSize: 13
                    visible: passField.text.length === 0
                }
            }
        }

        // Login button
        Button {
            id: loginBtn
            Layout.fillWidth: true
            Layout.topMargin: 6
            Layout.preferredHeight: 40
            Layout.minimumHeight: 40
            Layout.maximumHeight: 40
            text: "Login"
            onClicked: root.attemptLogin()

            contentItem: Text {
                text: loginBtn.text
                color: root.bgColor
                font.family: root.fontName
                font.pixelSize: 13
                font.weight: Font.Bold
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }

            background: Rectangle {
                color: loginBtn.hovered || loginBtn.activeFocus ? "#c9efff" : root.accentColor
                border.width: 0
                radius: 0
            }
        }

        // Error message
        Text {
            id: errorLabel
            Layout.fillWidth: true
            Layout.topMargin: 4
            horizontalAlignment: Text.AlignHCenter
            text: root.errorText
            color: root.errorColor
            font.family: root.fontName
            font.pixelSize: 12
            visible: root.errorText.length > 0
        }
    }

    // Bottom bar: session switcher (left) & power actions (right)
    RowLayout {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.leftMargin: 28
        anchors.rightMargin: 28
        anchors.bottomMargin: 22

        RowLayout {
            spacing: 8

            Text {
                text: "Session:"
                color: root.mutedColor
                font.family: root.fontName
                font.pixelSize: 12
            }

            ComboBox {
                id: sessionBox
                model: sessionModel
                textRole: "name"
                currentIndex: (sessionModel && sessionModel.lastIndex >= 0) ? sessionModel.lastIndex : 0
                Layout.preferredWidth: 200
                Layout.preferredHeight: 32
                Layout.minimumHeight: 32
                Layout.maximumHeight: 32

                contentItem: Text {
                    leftPadding: 10
                    rightPadding: 24
                    text: sessionBox.displayText
                    color: root.fgColor
                    font.family: root.fontName
                    font.pixelSize: 12
                    verticalAlignment: Text.AlignVCenter
                    elide: Text.ElideRight
                }

                indicator: Text {
                    anchors.right: parent.right
                    anchors.rightMargin: 10
                    anchors.verticalCenter: parent.verticalCenter
                    text: "▾"
                    color: root.accentColor
                    font.family: root.fontName
                    font.pixelSize: 12
                }

                background: Rectangle {
                    color: root.bgColor
                    border.width: 1
                    border.color: sessionBox.hovered || sessionBox.pressed ? root.accentColor : root.borderColor
                    radius: 0
                }

                delegate: ItemDelegate {
                    width: sessionBox.width
                    height: 32
                    highlighted: sessionBox.highlightedIndex === index

                    contentItem: Text {
                        text: model.name
                        color: highlighted ? root.bgColor : root.fgColor
                        font.family: root.fontName
                        font.pixelSize: 12
                        verticalAlignment: Text.AlignVCenter
                        elide: Text.ElideRight
                    }

                    background: Rectangle {
                        color: highlighted ? root.accentColor : root.bgColor
                    }
                }

                popup: Popup {
                    y: -height - 4
                    width: sessionBox.width
                    implicitHeight: Math.min(contentItem.implicitHeight, 240)
                    padding: 1

                    contentItem: ListView {
                        clip: true
                        implicitHeight: contentHeight
                        model: sessionBox.popup.visible ? sessionBox.delegateModel : null
                        currentIndex: sessionBox.highlightedIndex
                    }

                    background: Rectangle {
                        color: root.bgColor
                        border.width: 1
                        border.color: root.accentColor
                        radius: 0
                    }
                }
            }
        }

        Item { Layout.fillWidth: true }

        RowLayout {
            spacing: 12

            Button {
                id: rebootBtn
                text: "󰜉  Reboot"
                Layout.preferredHeight: 32
                Layout.minimumHeight: 32
                Layout.maximumHeight: 32
                onClicked: sddm.reboot()
                enabled: sddm.canReboot

                contentItem: Text {
                    text: rebootBtn.text
                    color: rebootBtn.hovered ? root.accentColor : root.mutedColor
                    font.family: root.fontName
                    font.pixelSize: 12
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    leftPadding: 10
                    rightPadding: 10
                }

                background: Rectangle {
                    color: "transparent"
                    border.width: 1
                    border.color: rebootBtn.hovered ? root.accentColor : root.borderColor
                    radius: 0
                }
            }

            Button {
                id: shutdownBtn
                text: "󰐥  Shutdown"
                Layout.preferredHeight: 32
                Layout.minimumHeight: 32
                Layout.maximumHeight: 32
                onClicked: sddm.powerOff()
                enabled: sddm.canPowerOff

                contentItem: Text {
                    text: shutdownBtn.text
                    color: shutdownBtn.hovered ? root.errorColor : root.mutedColor
                    font.family: root.fontName
                    font.pixelSize: 12
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    leftPadding: 10
                    rightPadding: 10
                }

                background: Rectangle {
                    color: "transparent"
                    border.width: 1
                    border.color: shutdownBtn.hovered ? root.errorColor : root.borderColor
                    radius: 0
                }
            }
        }
    }

    Connections {
        target: sddm
        function onLoginFailed() {
            root.errorText = "Login failed — check your password"
            passField.text = ""
            passField.forceActiveFocus()
        }
        function onLoginSucceeded() {
            root.errorText = ""
        }
    }

    Component.onCompleted: {
        passField.forceActiveFocus()
    }
}
