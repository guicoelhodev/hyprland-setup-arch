import QtQuick
import Quickshell
import Quickshell.Wayland
import ".."

PanelWindow {
    id: root
    property string panelName: ""
    property bool alignRight: false
    property int rightMargin: 8
    property int topGap: 6
    property bool interactiveFocus: false
    default property alias content: cardBody.data

    readonly property bool open: ShellState.activePanel === root.panelName

    signal opened()
    signal panelClosed()

    visible: root.open || cardWrap.opacity > 0.01
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "qs-hover-" + root.panelName
    WlrLayershell.keyboardFocus: root.interactiveFocus && root.open
        ? WlrKeyboardFocus.OnDemand
        : WlrKeyboardFocus.None

    readonly property int screenW: root.screen ? root.screen.width : ShellState.screenWidth
    readonly property int anchorCenterX: ShellState.getAnchorX(root.panelName, root.alignRight, root.rightMargin, root.implicitWidth)

    anchors {
        top: true
        left: true
    }
    margins {
        top: ShellState.barVisible ? Theme.barHeight : 0
        left: Math.max(8, Math.min(root.screenW - root.implicitWidth - 8, Math.round(root.anchorCenterX - root.implicitWidth / 2)))
    }

    implicitWidth: cardFrame.width + 4
    implicitHeight: root.topGap + cardFrame.height + 6

    onOpenChanged: {
        if (open) root.opened()
        else root.panelClosed()
    }

    // Full wrapper including top hover bridge so moving from the bar into the card never drops hover
    Item {
        id: hoverBridge
        anchors.fill: parent

        HoverHandler {
            onHoveredChanged: {
                if (hovered) ShellState.enterPanel(root.panelName)
                else ShellState.leavePanel(root.panelName)
            }
        }

        Item {
            id: cardWrap
            x: 2
            y: root.open ? root.topGap : Math.max(0, root.topGap - 6)
            width: cardFrame.width
            height: cardFrame.height
            opacity: root.open ? 1.0 : 0.0
            scale: root.open ? 1.0 : 0.98
            transformOrigin: Item.Top

            Behavior on opacity {
                NumberAnimation {
                    duration: root.open ? Theme.animNormal : Theme.animFast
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
                width: cardBody.childrenRect.width
                height: cardBody.childrenRect.height
                color: Theme.cardBg
                radius: Theme.cardRadius
                border.width: 1
                border.color: Theme.border
                clip: true

                Item {
                    id: cardBody
                    width: childrenRect.width
                    height: childrenRect.height
                }
            }
        }
    }

    Shortcut {
        sequence: "Escape"
        enabled: root.open
        onActivated: ShellState.closeAll()
    }
}
