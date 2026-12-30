//@ pragma UseQApplication
import Quickshell
import Quickshell.Io
import "components"

ShellRoot {
    TopBar {}
    PowerMenu {}
    CalendarPopover {}
    KeybindingsPopover {}
    SpotifastPopover {}
    BluetoothPopover {}
    WifiPopover {}
    AppLauncher {}
    ClipboardOverlay {}
    WallpaperPicker {}
    NotificationOverlay {}
    SysWidget {}

    IpcHandler {
        target: "shell"

        function toggleBar(): void {
            ShellState.barVisible = !ShellState.barVisible
        }
        function toggleLauncher(): void {
            ShellState.toggle("launcher")
        }
        function toggleClipboard(): void {
            ShellState.toggle("clipboard")
        }
        function toggleWallpaper(): void {
            ShellState.toggle("wallpaper")
        }
        function togglePower(): void {
            ShellState.toggle("power")
        }
        function toggleCalendar(): void {
            ShellState.toggle("calendar")
        }
        function toggleKeybindings(): void {
            ShellState.toggle("keybindings")
        }
        function toggleSpotifast(): void {
            ShellState.toggle("spotifast")
        }
        function toggleBluetooth(): void {
            ShellState.toggle("bluetooth")
        }
        function toggleWifi(): void {
            ShellState.toggle("wifi")
        }
        function toggleNotifications(): void {
            ShellState.toggle("notifications")
        }
        function closeAll(): void {
            ShellState.closeAll()
        }
    }
}
