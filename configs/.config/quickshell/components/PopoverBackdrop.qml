import QtQuick
import Quickshell
import Quickshell.Wayland
import ".."

PanelWindow {
    id: root
    property bool open: false
    property bool exclusiveKeyboard: true
    property int contentTopMargin: 0
    property int contentRightMargin: 0
    property int contentAlignH: Qt.AlignHCenter
    property int contentAlignV: Qt.AlignTop
    property color dimColor: "#44000000"
    default property alias content: container.data

    signal dismissed()

    visible: root.open || animWrap.opacity > 0.01
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "qs-popover"
    WlrLayershell.keyboardFocus: root.open
        ? (root.exclusiveKeyboard ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.OnDemand)
        : WlrKeyboardFocus.None

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    // Smoothly dimmed backdrop
    Rectangle {
        anchors.fill: parent
        color: root.dimColor
        opacity: root.open ? 1.0 : 0.0
        Behavior on opacity {
            NumberAnimation {
                duration: root.open ? Theme.animNormal : Theme.animFast
                easing.type: Easing.OutCubic
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.dismissed()
        }
    }

    Item {
        id: animWrap
        width: container.width
        height: container.height
        x: {
            if (root.contentAlignH === Qt.AlignLeft) return root.contentRightMargin
            if (root.contentAlignH === Qt.AlignRight) return parent.width - width - root.contentRightMargin
            return Math.round((parent.width - width) / 2)
        }
        y: {
            if (root.contentAlignV === Qt.AlignTop) return root.contentTopMargin
            if (root.contentAlignV === Qt.AlignBottom) return parent.height - height - root.contentTopMargin
            return Math.round((parent.height - height) / 2)
        }
        opacity: root.open ? 1.0 : 0.0
        scale: root.open ? 1.0 : 0.9
        transformOrigin: Item.Center

        Behavior on opacity {
            NumberAnimation {
                duration: root.open ? 150 : 100
                easing.type: Easing.OutCubic
            }
        }
        Behavior on scale {
            NumberAnimation {
                duration: root.open ? 150 : 100
                easing.type: Easing.OutCubic
            }
        }

        Item {
            id: container
            width: childrenRect.width
            height: childrenRect.height

            // Swallow clicks inside the popover so backdrop doesn't close it
            MouseArea {
                anchors.fill: parent
                z: -1
                onClicked: {}
            }
        }
    }

    Shortcut {
        sequence: "Escape"
        enabled: root.open
        onActivated: root.dismissed()
    }
}
