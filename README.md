# Hyprland Setup — Arch Linux

Personal guide, *dotfiles*, and interactive **pure-Bash** installer to replicate my minimalist **Hyprland** setup on **Arch Linux**, with support for both **AMD** and **NVIDIA** GPUs.

## Prerequisites

- **Arch Linux** (or derivative using `pacman`), installed and up to date
- Active internet connection
- `git` installed *(an AUR helper like `paru` or `yay` is detected automatically; if neither is found, the installer can install `paru-bin` or `yay-bin` for you)*

## Usage

```bash
git clone https://github.com/guicoelhodev/hyprland-setup-arch.git
cd hyprland-setup-arch
./install.sh
```

`install.sh` follows a linear **2-phase, 5-step** flow — all questions are asked upfront with a single confirmation before anything runs:

1. **Prerequisites & AUR Helper:** automatically detects `paru` or `yay` (asks which one if both are installed). If neither is installed, offers to install `paru-bin` or `yay-bin` so you can continue.
2. **Interactive Configuration:** answer all choices at once (GPU, keyboard layout, `syswidget.py`, Waybar `mpris` config for Spotifast, `btop`/`fastfetch`, Zsh + Oh My Posh, Display Manager: keep current / TTY, themed `SDDM`, or `greetd + tuigreet`), review the summary, and confirm once.
   - *Spotifast note:* the installer only keeps or removes the Waybar `mpris` config — install `spotifast` / `spotifast-bin` separately if you want it.
3. **Installing Packages:** authenticates `sudo` once and installs all selected official and AUR packages in batch (`--noconfirm`).
4. **Deploying Dotfiles:** creates `~/wallpapers`, copies bundled wallpapers, and **copies** `configs/` into `$HOME` with **automatic backups** (`*.bak.<timestamp>`) of existing files. Customizations are applied only to the copies in `$HOME`.
5. **Services & Summary:** enables `NetworkManager`, `bluetooth`, and the selected Display Manager, then prints a summary.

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
│   ├── greetd/             # greetd + tuigreet configuration
│   ├── sddm/minimal-dark/  # Custom Qt6 dark SDDM theme (Lady.png)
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
│   ├── 02-configure.sh
│   ├── 03-install-packages.sh
│   ├── 04-dotfiles.sh
│   └── 05-services.sh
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
