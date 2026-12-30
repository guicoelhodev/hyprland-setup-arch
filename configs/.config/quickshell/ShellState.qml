pragma Singleton
import QtQuick

QtObject {
    id: state
    property bool barVisible: true
    property string activePanel: ""
    property bool dnd: false
    property int unreadNotifications: 0

    property string hoveredTrigger: ""
    property string hoveredPanel: ""
    property string pendingPanel: ""
    property bool holdPanelOpen: false
    property var anchorXMap: ({})
    property int screenWidth: 1920

    function setAnchorX(name, cx) {
        const val = Math.round(cx)
        if (anchorXMap[name] === val) return
        const next = Object.assign({}, anchorXMap)
        next[name] = val
        anchorXMap = next
    }

    function getAnchorX(name, fallbackAlignRight, fallbackRightMargin, cardWidth) {
        if (Object.prototype.hasOwnProperty.call(anchorXMap, name)) {
            return anchorXMap[name]
        }
        return fallbackAlignRight
            ? screenWidth - fallbackRightMargin - cardWidth / 2
            : screenWidth / 2
    }

    readonly property var barPanels: ["power", "calendar", "keybindings", "spotifast", "bluetooth", "wifi", "notifications"]

    function isBarPanel(name) {
        return barPanels.indexOf(name) !== -1
    }

    property Timer openTimer: Timer {
        interval: 110
        repeat: false
        onTriggered: {
            if (state.hoveredTrigger === state.pendingPanel && state.pendingPanel !== "") {
                state.activePanel = state.pendingPanel
            }
        }
    }

    property Timer closeTimer: Timer {
        interval: 220
        repeat: false
        onTriggered: {
            if (state.holdPanelOpen) return
            if (state.isBarPanel(state.activePanel) &&
                state.hoveredTrigger !== state.activePanel &&
                state.hoveredPanel !== state.activePanel) {
                state.activePanel = ""
            }
        }
    }

    function enterTrigger(name) {
        hoveredTrigger = name
        closeTimer.stop()
        // Don't interrupt modal overlays (launcher, clipboard, wallpaper)
        if (activePanel !== "" && !isBarPanel(activePanel)) return
        // Switch instantly if another bar popover is already open
        if (activePanel !== "" && isBarPanel(activePanel)) {
            openTimer.stop()
            activePanel = name
            return
        }
        pendingPanel = name
        openTimer.restart()
    }

    function leaveTrigger(name) {
        if (hoveredTrigger === name) {
            hoveredTrigger = ""
        }
        if (pendingPanel === name) {
            openTimer.stop()
            pendingPanel = ""
        }
        if (activePanel === name && !holdPanelOpen) {
            closeTimer.restart()
        }
    }

    function enterPanel(name) {
        hoveredPanel = name
        closeTimer.stop()
    }

    function leavePanel(name) {
        if (hoveredPanel === name) {
            hoveredPanel = ""
        }
        if (activePanel === name && hoveredTrigger !== name && !holdPanelOpen) {
            closeTimer.restart()
        }
    }

    function toggle(name) {
        openTimer.stop()
        closeTimer.stop()
        pendingPanel = ""
        holdPanelOpen = false
        if (activePanel === name) {
            activePanel = ""
        } else {
            activePanel = name
        }
    }

    function closeAll() {
        openTimer.stop()
        closeTimer.stop()
        pendingPanel = ""
        hoveredTrigger = ""
        hoveredPanel = ""
        holdPanelOpen = false
        activePanel = ""
    }
}
