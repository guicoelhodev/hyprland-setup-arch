<div align="center">

# Hyprland Setup — Arch Linux

Minimalist, zero-gap **Hyprland** desktop powered by a single-process **Quickshell** UI — installed hands-free in pure Bash.

<br />

![Arch Linux](https://img.shields.io/badge/Arch_Linux-0d0f12?style=for-the-badge&logo=arch-linux&logoColor=a6e3ff)
![Hyprland](https://img.shields.io/badge/Hyprland-0d0f12?style=for-the-badge&logo=wayland&logoColor=a6e3ff)
![Quickshell](https://img.shields.io/badge/Quickshell-0d0f12?style=for-the-badge&logo=qt&logoColor=a6e3ff)
![Pure Bash](https://img.shields.io/badge/Pure_Bash-0d0f12?style=for-the-badge&logo=gnubash&logoColor=a6e3ff)
![GPU: AMD | NVIDIA](https://img.shields.io/badge/GPU-AMD_%7C_NVIDIA-0d0f12?style=for-the-badge&labelColor=0d0f12&color=1a2230&logoColor=a6e3ff)

<p>
  <a href="#-quick-start">Install</a> &nbsp;·&nbsp;
  <a href="#%EF%B8%8F-shortcuts">Shortcuts</a> &nbsp;·&nbsp;
  <a href="#-under-the-hood">Stack</a> &nbsp;·&nbsp;
  <a href="#-under-the-hood">Details</a>
</p>

<br />

<img src=".github/demo.webp" alt="Hyprland Quickshell Desktop Demo" width="100%" />

<p><sub>Hover popovers · Floating <code>SysWidget</code> · Virtualized <code>AppLauncher</code> · Live <kbd>Super</kbd> + <kbd>W</kbd> wallpaper switcher</sub></p>

</div>

---

## ⚡ Quick Start

```bash
git clone https://github.com/guicoelhodev/hyprland-setup-arch.git
cd hyprland-setup-arch
./install.sh
```

> [!IMPORTANT]
> Run `./install.sh` as your **normal user** (not `sudo`). Every existing folder in `~/.config` is backed up as `*.bak.<timestamp>`, and you review a full summary before confirming once.

---

## ✨ Why This Setup

<table>
  <tr>
    <td width="50%" valign="top">
      <strong>⚡ Single-Process Shell</strong><br />
      One <strong>Quickshell</strong> (QtQuick) process replaces Waybar, Rofi, and SwayNC for a crisp, low-RAM (~200 MB PSS) desktop.
    </td>
    <td width="50%" valign="top">
      <strong>🖱️ Hover-First UI</strong><br />
      Smooth floating popovers for calendar, Wi-Fi, Bluetooth, media (Spotifast, Spotify &amp; any MPRIS player), notifications, power menu, and bottom-right <code>SysWidget</code>.
    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <strong>🤖 Hands-Free Bash Installer</strong><br />
      Answer once, review a summary, and let <code>install.sh</code> handle <code>paru</code>/<code>yay</code>, AMD/NVIDIA drivers, dotfiles, and optional SDDM / <code>greetd</code>.
    </td>
    <td width="50%" valign="top">
      <strong>🧊 Zero-Bloat Hyprland</strong><br />
      Native <code>hyprland.lua</code> config with zero gaps, no blur/shadow overhead, <code>kitty</code> + <code>yazi</code>, and built-in wallpaper switching (<code>hyprpaper</code> + <code>hyprlock</code>).
    </td>
  </tr>
</table>

---

## ⌨️ Shortcuts

Hover or click the **dot (`●`)** next to the clock anytime to open the searchable floating cheatsheet, or see the full list in [docs/keybindings.md](docs/keybindings.md).

| Shortcut | Action | Shortcut | Action |
| :--- | :--- | :--- | :--- |
| <kbd>Super</kbd> + <kbd>Enter</kbd> | Terminal (`kitty`) | <kbd>Super</kbd> + <kbd>Q</kbd> | Close active window |
| <kbd>Super</kbd> + <kbd>D</kbd> | App launcher | <kbd>Super</kbd> + <kbd>H</kbd>/<kbd>J</kbd>/<kbd>K</kbd>/<kbd>L</kbd> | Move focus (Vim style) |
| <kbd>Super</kbd> + <kbd>E</kbd> | File manager (`yazi`) | <kbd>Super</kbd> + <kbd>1</kbd>–<kbd>9</kbd>, <kbd>0</kbd> | Switch workspace `1..10` |
| <kbd>Super</kbd> + <kbd>W</kbd> | Wallpaper picker | <kbd>Super</kbd> + <kbd>Shift</kbd> + <kbd>E</kbd> | Power menu |
| <kbd>Super</kbd> + <kbd>V</kbd> | Clipboard history | <kbd>Super</kbd> + <kbd>Shift</kbd> + <kbd>Esc</kbd> | Lock screen (`hyprlock`) |
| <kbd>Super</kbd> + <kbd>Shift</kbd> + <kbd>S</kbd> | Area screenshot | | |

---

## 📦 Under the Hood

<details>
<summary><strong>What's Included (Full Stack)</strong></summary>

<br />

| Category | Tool / Config | Purpose |
| :--- | :--- | :--- |
| **Compositor** | `hyprland` (`hyprland.lua`) | Native Lua config, flat zero-gap layout, Vim-style bindings |
| **Desktop Shell** | `quickshell` (QtQuick) | Unified bar, app launcher with usage history, notifications, clipboard history, wallpaper picker, hover popovers & `SysWidget` |
| **Terminal & Files** | `kitty` + `yazi` | GPU-accelerated terminal & keyboard-driven file manager |
| **Session & Idle** | `hyprlock`, `hypridle`, `hyprpaper`, `hyprsunset`, `hyprshutdown` | Lock screen, power management, wallpaper daemon, night light & clean shutdown |
| **Login Manager** *(optional)* | `sddm` (custom dark theme) / `greetd + tuigreet` / keep current | Matching graphical greeter, ultra-light TUI, or leave yours untouched |
| **Terminal Extras** *(optional)* | `btop` + `fastfetch` | Pre-configured system monitor & fetch info |
| **Shell** *(optional)* | `zsh` + Oh My Posh (`zen.toml`) | Modular Zsh setup with `fzf`, `eza` & `neovim` |
| **Appearance** | `Bibata-Modern-Ice` + `JetBrainsMono Nerd Font` | Sharp dark GTK3/GTK4 styling & crisp icons |

</details>

<details>
<summary><strong>How the 5-Step Installer Works</strong></summary>

<br />

1. **Preflight & AUR Helper** — verifies non-root user and `pacman`, auto-detects `paru`/`yay` (or offers to install `paru-bin` / `yay-bin`).
2. **Interactive Configuration** — asks everything upfront: GPU (`AMD`, `NVIDIA`, `Hybrid`, or `Intel / Skip`), keyboard layout (`us-intl` or `br-abnt2`), `SysWidget`, top bar MPRIS module, `btop`/`fastfetch`, Zsh + Oh My Posh, and Display Manager — then displays a summary for a **single confirmation**.
3. **Installing Packages** — runs one batched `pacman -Syu --needed --noconfirm` pass and one AUR pass with `sudo` keep-alive.
4. **Deploying Dotfiles** — creates `~/wallpapers`, copies bundled wallpapers, backs up existing `~/.config/*` folders, deploys `configs/`, and applies your choices only to the copies in `$HOME`.
5. **Services & Summary** — enables `NetworkManager`, `bluetooth`, and your selected Display Manager, then prints next steps.

</details>

<details>
<summary><strong>Wallpapers & Post-Installation Notes</strong></summary>

<br />

- **Wallpapers (`~/wallpapers/`):** `Lady.png` (default) and `Anime-Purple-Eyes.png` are bundled automatically (`~/Wallpapers/` is also detected as a fallback). Subfolders up to **2 levels deep** and `.jpg`, `.jpeg`, `.png`, `.webp`, `.bmp` files are supported. Selecting a wallpaper with <kbd>Super</kbd> + <kbd>W</kbd> updates both `hyprpaper` and `hyprlock` and persists across reboots.
- **Media module (MPRIS):** works out of the box with **Spotifast**, standard **Spotify**, or any MPRIS player (non-Spotify players show a generic music icon). To use [Spotifast](https://spotifast.rocks), install it separately (e.g. `paru -S spotifast-bin`).
- **NVIDIA users:** ensure the matching kernel driver (`nvidia-open` or `nvidia-dkms`) is installed for your kernel.
- **Oh My Zsh (optional):** if you enabled Zsh, install Oh My Zsh and plugins (`zsh-autosuggestions`, `zsh-syntax-highlighting`, `fast-syntax-highlighting`) for the full setup.
- **First login:** reboot or log out and choose **Hyprland** (or run `Hyprland` from TTY).

</details>

<details>
<summary><strong>Repository Structure</strong></summary>

<br />

```text
hyprland-setup-arch/
├── install.sh                  # Pure-Bash linear orchestrator
├── .github/
│   └── demo.webp               # Animated 16:9 demo (720p, 2x) shown above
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

> [!TIP]
> Press <kbd>Super</kbd> + <kbd>W</kbd> anytime to switch wallpapers (desktop + lock screen together), or hover/click the **`●`** dot on the top bar for the live keybindings cheatsheet.
