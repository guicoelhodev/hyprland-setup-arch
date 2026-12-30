<div align="center">

# Hyprland Setup — Arch Linux

A minimalist, flat, zero-gap **Hyprland** desktop for **Arch Linux** — with a clean **pure-Bash** installer that lets you choose everything upfront and runs hands-free from start to finish.

![Arch Linux](https://img.shields.io/badge/Arch_Linux-1793D1?style=for-the-badge&logo=arch-linux&logoColor=white)
![Hyprland](https://img.shields.io/badge/Hyprland-58E1FF?style=for-the-badge&logo=wayland&logoColor=black)
![Pure Bash](https://img.shields.io/badge/Installer-Pure_Bash-0d0f12?style=for-the-badge&logo=gnubash&logoColor=a6e3ff)
![GPU Support](https://img.shields.io/badge/GPU-AMD_%7C_NVIDIA-2a2f3a?style=for-the-badge)

<br />

<a href=".github/demo.mp4"><img src=".github/demo.webp" alt="Hyprland Quickshell Desktop Demo" width="900" /></a>

<p><strong><a href=".github/demo.mp4">▶ Open full HD MP4 (1280×720, 30 fps)</a></strong> — hover popovers on the top bar, floating <code>SysWidget</code>, <code>AppLauncher</code>, and <code>Super + W</code> Wallpaper Picker.</p>

</div>

---

## Highlights

- **Minimal & low RAM:** zero-gap tiling, no blur/shadow bloat, native `hyprland.lua` configuration, and a single unified **Quickshell** (QtQuick) process powering the bar, launcher, notifications, popovers, and desktop widget.
- **Linear, stress-free installer:** answer every question once, review a clear summary, confirm a single time, and let it install unattended with `sudo` keep-alive and `--noconfirm`.
- **Automatic AUR helper handling:** detects `paru` or `yay` automatically; if neither is installed, it offers to install `paru-bin` or `yay-bin` for you.
- **Safe on existing setups:** every existing folder in `~/.config` is backed up as `*.bak.<timestamp>` before copying, and you can choose to leave your current login manager untouched.
- **AMD & NVIDIA ready:** picks the right userspace drivers and toggles NVIDIA environment variables in `hyprland.lua` automatically.
- **Unified Quickshell UI:** sleek Tokyo Night top bar, hover/click popovers (calendar, Wi-Fi, Bluetooth, Spotifast MPRIS, notifications, power menu), desktop system monitor (`SysWidget`), app launcher, clipboard history, wallpaper picker, and a **searchable keybindings cheatsheet** right from the dot (`●`) next to the clock.
- **Optional custom login screen:** includes a matching Qt6 dark **SDDM** theme (`Lady.png` + `#0d0f12`/`#a6e3ff`) and an ultra-light **`greetd + tuigreet`** TUI option.

---

## Quick Start

On a fresh or existing **Arch Linux** install (with `git` and internet access):

```bash
git clone https://github.com/guicoelhodev/hyprland-setup-arch.git
cd hyprland-setup-arch
./install.sh
```

> **Note:** Do not run `./install.sh` with `sudo`. It will ask for your password once during the package installation step.

---

## What's Included

| Category | Tool / Config | Purpose |
| :--- | :--- | :--- |
| **Compositor** | `hyprland` (`hyprland.lua`) | Native Lua config, flat zero-gap layout, Vim-style bindings |
| **Desktop Shell** | `quickshell` (QtQuick) | Unified single-process top bar, launcher (`Super + D`), notifications, clipboard history, wallpaper picker, Wi-Fi/Bluetooth/calendar/Spotifast popovers, power menu & keybindings cheatsheet (`●`) |
| **Terminal & Files** | `kitty` + `yazi` | Fast GPU terminal & keyboard-driven file manager |
| **Session & Idle** | `hyprlock`, `hypridle`, `hyprpaper`, `hyprsunset`, `hyprshutdown` | Lock screen, power management, wallpaper daemon, night light & clean shutdown |
| **Login Manager** *(optional)* | `sddm` (custom theme) / `greetd + tuigreet` / keep current | Choose a matching graphical screen, ultra-light TUI, or leave yours untouched |
| **Desktop Widget** *(optional)* | `SysWidget.qml` (Quickshell) | Compact bottom-right CPU / RAM / temp monitor (expands on hover) |
| **Terminal Extras** *(optional)* | `btop` + `fastfetch` | Pre-configured system monitor & fetch info |
| **Shell** *(optional)* | `zsh` + Oh My Posh (`zen.toml`) | Clean modular Zsh config with `fzf`, `eza` & `neovim` |
| **Appearance** | `Bibata-Modern-Ice` (`bibata-cursor-theme-bin`) + `JetBrainsMono Nerd Font` | Sharp dark GTK3/GTK4 styling & crisp icons |

---

## How the Installer Works

`install.sh` runs in **5 linear steps**:

1. **Prerequisites & AUR Helper** — verifies non-root user and `pacman`, auto-detects `paru`/`yay` (or offers to install `paru-bin` / `yay-bin`).
2. **Interactive Configuration** — asks everything upfront:
   - GPU (`AMD`, `NVIDIA`, `Hybrid`, or `Intel / Skip`)
   - Keyboard layout (`us-intl` or `br-abnt2`)
   - Desktop system monitor widget (`SysWidget`)
   - Quickshell top bar MPRIS module for **Spotifast** *(config only — install Spotifast separately if desired)*
   - Terminal utilities (`btop` & `fastfetch`)
   - **Zsh + Oh My Posh**
   - Display Manager (`Keep current / TTY`, custom dark `SDDM`, or `greetd + tuigreet`)
   - Shows a **Configuration Summary** and asks **one confirmation** before making any changes.
3. **Installing Packages** — runs a single `pacman -Syu --needed --noconfirm` batch and a single AUR batch.
4. **Deploying Dotfiles** — creates `~/wallpapers`, copies bundled wallpapers (`Lady.png`, `Anime-Purple-Eyes.png`), backs up existing configs, copies `configs/` to `$HOME`, and applies your choices only to the copies in `$HOME`.
5. **Services & Summary** — enables `NetworkManager`, `bluetooth`, and your chosen Display Manager (if any), then prints next steps.

---

## Essential Shortcuts

Click the **dot (`●`)** next to the clock on the top bar anytime to open the searchable floating cheatsheet, or browse the full table in [docs/keybindings.md](docs/keybindings.md).

| Shortcut | Action |
| :--- | :--- |
| `Super + Enter` | Open terminal (`kitty`) |
| `Super + D` | Application launcher (`quickshell`) |
| `Super + E` | File manager (`yazi`) |
| `Super + W` | Wallpaper picker |
| `Super + V` | Clipboard history |
| `Super + Shift + S` | Screenshot area to clipboard |
| `Super + Q` | Close active window |
| `Super + H / J / K / L` | Move focus (Vim style) |
| `Super + 1..9, 0` | Switch workspace `1..10` |
| `Super + Shift + E` | Power menu |
| `Super + Shift + Esc` | Lock screen (`hyprlock`) |

---

## Wallpapers

The Wallpaper Picker is built directly into Quickshell and syncs both your desktop background (`hyprpaper`) and lock screen (`hyprlock`).

- **Where to add photos:** place your images inside **`~/wallpapers/`** (created automatically by the installer with `Lady.png` and `Anime-Purple-Eyes.png`). `~/Wallpapers/` is also detected as a fallback if `~/wallpapers/` does not exist.
- **Subfolders:** images organized in subfolders up to **2 levels deep** are discovered automatically.
- **Supported formats:** `.jpg`, `.jpeg`, `.png`, `.webp`, `.bmp`.
- **How to switch:** press **`Super + W`** to open the picker, type to filter by filename, and click a thumbnail (or press `Enter`) to apply it immediately — the selection persists across reboots.

---

## Repository Structure

<details>
<summary><strong>Click to view directory tree</strong></summary>

```text
hyprland-setup-arch/
├── install.sh                  # Pure-Bash linear orchestrator
├── .github/
│   ├── demo.webp               # Animated 16:9 demo shown in this README
│   └── demo.mp4                # Full 720p30 H.264 desktop demo
├── configs/
│   ├── .config/
│   │   ├── btop/
│   │   ├── fastfetch/
│   │   ├── gtk-3.0/
│   │   ├── gtk-4.0/
│   │   ├── hypr/               # hyprland.lua, hypridle, hyprlock, hyprpaper & hyprsunset
│   │   ├── kitty/
│   │   ├── ohmyposh/
│   │   ├── quickshell/         # Unified QtQuick shell (bar, launcher, notifications, popovers, SysWidget)
│   │   └── zshrc/
│   ├── .zshrc                  # Sanitized modular Zsh loader
│   ├── greetd/                 # greetd + tuigreet config
│   ├── sddm/minimal-dark/      # Custom Qt6 dark SDDM theme
│   └── wallpapers/             # Lady.png (default) & Anime-Purple-Eyes.png
├── packages/                   # Clean pacman & AUR package lists
├── scripts/
│   ├── lib/                    # ui.sh & backup.sh helpers
│   ├── 01-preflight.sh
│   ├── 02-configure.sh
│   ├── 03-install-packages.sh
│   ├── 04-dotfiles.sh
│   └── 05-services.sh
├── docs/
│   └── keybindings.md          # Complete keybindings reference
└── README.md
```

</details>

---

## Post-Installation Notes

- **Wallpapers:** `Lady.png` (default) and `Anime-Purple-Eyes.png` are copied to `~/wallpapers/`. Press **`Super + W`** to switch between them — both desktop and lock screen update together.
- **NVIDIA users:** make sure the matching kernel driver (`nvidia-open` or `nvidia-dkms`) is installed for your kernel.
- **Spotifast (optional):** if you kept the top bar MPRIS module, install [Spotifast](https://spotifast.rocks) separately via your AUR helper (e.g. `paru -S spotifast-bin`).
- **Oh My Zsh (optional):** if you enabled the Zsh config, install Oh My Zsh and its plugins (`zsh-autosuggestions`, `zsh-syntax-highlighting`, `fast-syntax-highlighting`) for the full experience.
- **Reboot or log out** and pick **Hyprland** (or run `Hyprland` from TTY).
