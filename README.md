# Hyprland Setup — Arch Linux

Personal guide, *dotfiles*, and interactive **pure-Bash** installer to replicate my minimalist **Hyprland** setup on **Arch Linux**, with support for both **AMD** and **NVIDIA** GPUs.

## Prerequisites

- **Arch Linux** (or derivative using `pacman`), installed and up to date
- Active internet connection
- `git` installed
- **`paru` or `yay` already installed** — the installer requires one of them and does not install AUR helpers automatically

## Usage

```bash
git clone git@github.com:guicoelhodev/hyprland-setup-arch.git
cd hyprland-setup-arch
./install.sh
```

`install.sh` guides you through 6 interactive steps:

1. **Prerequisites & AUR Helper:** choose between `paru` and `yay` and verify it is installed (aborts otherwise).
2. **GPU (AMD / NVIDIA / Hybrid / Intel):** installs the appropriate userspace drivers and adjusts environment variables in `hyprland.lua`.
3. **Core Packages:** installs official packages (`packages/core.txt`) via `pacman` and required AUR packages (`packages/aur.txt`).
4. **Preferences & Optional Modules:**
   - Keyboard layout (`us-intl` or `br-abnt2`)
   - Desktop system monitor widget (`syswidget.py`)
   - Waybar `mpris` module for **Spotifast** (`https://spotifast.rocks`, a native lightweight Spotify client on the AUR), with an option to install it right away
   - Terminal utilities (`btop` and `fastfetch`)
   - **Zsh + Oh My Posh** (`zsh`, `fzf`, `eza`, `neovim`, `oh-my-posh-bin`)
   - Display Manager (`GDM`, `SDDM`, or keep current / TTY)
5. **Dotfiles:** creates `~/wallpapers`, copies bundled wallpapers, and **copies** `configs/` into `$HOME` with **automatic backups** (`*.bak.<timestamp>`) of existing files. Customizations are applied only to the copies in `$HOME`.
6. **Services:** enables `NetworkManager`, `bluetooth`, and the selected Display Manager, then prints a summary.

## Repository Structure

```text
hyprland-setup-arch/
├── install.sh              # Interactive orchestrator (pure Bash)
├── configs/                # Dotfiles mirroring $HOME directly
│   ├── .config/
│   │   ├── bashrc/
│   │   ├── btop/
│   │   ├── fastfetch/
│   │   ├── gtk-3.0/
│   │   ├── gtk-4.0/
│   │   ├── hypr/           # hyprland.lua, hypridle, hyprlock, hyprpaper, hyprsunset & scripts/
│   │   ├── kitty/
│   │   ├── ohmyposh/
│   │   ├── rofi/
│   │   ├── swaync/
│   │   ├── waybar/
│   │   └── zshrc/
│   ├── .zshrc              # Sanitized modular Zsh loader
│   └── wallpapers/         # Bundled wallpapers (Lady.png, Anime-Purple-Eyes.png)
├── packages/               # Package lists (pacman & AUR)
│   ├── aur.txt
│   ├── core.txt
│   ├── gpu-amd.txt
│   ├── gpu-nvidia.txt
│   ├── optional-shell.txt
│   └── optional-terminal.txt
├── scripts/                # Modular installer steps
│   ├── lib/
│   │   ├── backup.sh
│   │   └── ui.sh
│   ├── 01-preflight.sh
│   ├── 02-gpu.sh
│   ├── 03-packages.sh
│   ├── 04-optional.sh
│   ├── 05-dotfiles.sh
│   └── 06-services.sh
├── docs/
│   └── keybindings.md      # Complete Hyprland keybindings reference
└── README.md
```

## Keybindings

See the full reference in [docs/keybindings.md](docs/keybindings.md), or click the blue dot (`●`) next to the clock on Waybar to open the searchable floating cheatsheet.

## Post-Installation

- Default wallpapers `Lady.png` and `Anime-Purple-Eyes.png` are copied automatically to `~/wallpapers/`. Press `Super + W` to switch between them or add your own.
- For **NVIDIA** GPUs, make sure the matching kernel driver (`nvidia-open` or `nvidia-dkms`) is installed for your kernel.
- Log out (or reboot) and select **Hyprland**.

## Roadmap

- [x] Initial repository and documentation
- [x] Document Hyprland keybindings (`docs/keybindings.md`)
- [x] Add Hyprland and utility dotfiles
- [x] Create package lists (`packages/`) and pure-Bash `.sh` installer
- [x] Add floating Waybar keybindings cheatsheet
- [ ] Add screenshots of the setup
