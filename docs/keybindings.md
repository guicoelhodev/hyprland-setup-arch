# Hyprland Keybindings

Reference for the keybindings configured in `configs/.config/hypr/hyprland.lua` (`mainMod = SUPER`).

## Apps & Utilities

| Shortcut | Action | Dependency / Script |
| :--- | :--- | :--- |
| `Super + Enter` | Open terminal | `kitty` |
| `Super + D` | Application launcher | `qs ipc call shell toggleLauncher` (`quickshell`) |
| `Super + B` | Toggle top bar | `qs ipc call shell toggleBar` (`quickshell`) |
| `Super + E` | File manager | `kitty -e yazi` |
| `Super + V` | Clipboard history | `cliphist`, `wl-clipboard`, `qs ipc call shell toggleClipboard` (`quickshell`) |
| `Super + W` | Wallpaper picker | `qs ipc call shell toggleWallpaper` (`quickshell`) |
| `Super + Shift + S` | Screenshot area (clipboard) | `grimblast` |
| `Super + N` | Toggle night light | `hyprsunset` |

## Session

| Shortcut | Action | Dependency / Script |
| :--- | :--- | :--- |
| `Super + Shift + Esc` | Lock screen | `hyprlock` |
| `Super + Shift + E` | Power menu | `qs ipc call shell togglePower` (`quickshell`) |

## Windows & Mouse

| Shortcut | Action |
| :--- | :--- |
| `Super + Q` | Close active window |
| `Super + F` | Toggle fullscreen |
| `Super + M` | Toggle maximize |
| `Super + T` | Toggle floating |
| `Super + Shift + I` | Toggle split direction (`dwindle`) |
| `Super + Left Click` | Move window |
| `Super + Right Click` | Resize window |

## Vim Navigation (`H / J / K / L`)

| Shortcut | Action |
| :--- | :--- |
| `Super + H / J / K / L` | Focus (left / down / up / right) |
| `Super + Ctrl + H / J / K / L` | Swap window position |
| `Super + Alt + H / J / K / L` | Swap window position |
| `Super + Shift + H / J / K / L` | Resize window (`±100px`, repeating) |

## Workspaces (`1..9, 0` → Workspaces `1..10`)

| Shortcut | Action |
| :--- | :--- |
| `Super + 1..9, 0` | Switch to workspace `1..10` |
| `Super + Shift + 1..9, 0` | Move active window to workspace `1..10` |

## Hardware Keys (Audio, Brightness & Media)

Work even when the screen is locked (`locked = true`):

| Key | Action | Dependency |
| :--- | :--- | :--- |
| `XF86AudioRaiseVolume` | Volume up (`+5%`, max 100%) | `wireplumber` (`wpctl`) |
| `XF86AudioLowerVolume` | Volume down (`-5%`) | `wireplumber` (`wpctl`) |
| `XF86AudioMute` | Mute/unmute audio output | `wireplumber` (`wpctl`) |
| `XF86AudioMicMute` | Mute/unmute microphone | `wireplumber` (`wpctl`) |
| `XF86MonBrightnessUp` | Brightness up (`+5%`) | `brightnessctl` |
| `XF86MonBrightnessDown` | Brightness down (`-5%`) | `brightnessctl` |
| `XF86AudioNext` / `Prev` | Next / previous track | `playerctl` |
| `XF86AudioPlay` / `Pause` | Play / Pause | `playerctl` |
