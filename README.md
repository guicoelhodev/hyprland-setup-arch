# Hyprland Setup — Arch Linux

Guia pessoal, *dotfiles* e instalador interativo em **Bash puro** para replicar meu ambiente **Hyprland** no **Arch Linux**, com suporte a **AMD** e **NVIDIA**.

## Pré-requisitos

- **Arch Linux** (ou derivado com `pacman`) instalado e atualizado
- Acesso à internet
- `git` instalado
- **`paru` ou `yay` já instalado** — o instalador exige um dos dois como pré-requisito e não instala AUR helpers automaticamente

## Como usar

```bash
git clone git@github.com:guicoelhodev/hyprland-setup-arch.git
cd hyprland-setup-arch
./install.sh
```

O script `install.sh` conduz a instalação em 6 etapas interativas:

1. **Pré-requisitos e AUR Helper:** escolhe entre `paru` e `yay` e verifica se o escolhido está instalado (aborta caso contrário).
2. **GPU (AMD / NVIDIA / Híbrida / Intel):** instala os pacotes userspace adequados e ajusta automaticamente as variáveis de ambiente no `hyprland.lua`.
3. **Pacotes Base:** instala os pacotes oficiais (`packages/core.txt`) via `pacman` e os obrigatórios do AUR (`packages/aur.txt`).
4. **Preferências e Módulos Opcionais:**
   - Layout de teclado (`us-intl` ou `br-abnt2`)
   - Widget de monitoramento na área de trabalho (`syswidget.py`)
   - Módulo `mpris` da Waybar para o **Spotifast** (`https://spotifast.rocks`, cliente nativo e leve para Spotify via AUR), com opção de instalar o pacote
   - Utilitários de terminal (`btop` e `fastfetch`)
   - Shell **Zsh + Oh My Posh** (`zsh`, `fzf`, `eza`, `neovim`, `oh-my-posh-bin`)
   - Display Manager (`GDM`, `SDDM` ou manter atual / TTY)
5. **Dotfiles:** cria `~/wallpapers` e **copia** os arquivos de `configs/` para `$HOME` com **backup automático** (`*.bak.<timestamp>`) do que já existir, aplicando suas escolhas somente nas cópias em `$HOME`.
6. **Serviços:** habilita `NetworkManager`, `bluetooth` e o Display Manager selecionado, e exibe o resumo final.

## Estrutura do repositório

```text
hyprland-setup-arch/
├── install.sh              # Orquestrador interativo (Bash puro)
├── configs/                # Dotfiles espelhando diretamente o $HOME
│   ├── .config/
│   │   ├── bashrc/
│   │   ├── btop/
│   │   ├── fastfetch/
│   │   ├── gtk-3.0/
│   │   ├── gtk-4.0/
│   │   ├── hypr/           # hyprland.lua, hypridle, hyprlock, hyprpaper, hyprsunset e scripts/
│   │   ├── kitty/
│   │   ├── ohmyposh/
│   │   ├── rofi/
│   │   ├── swaync/
│   │   ├── waybar/
│   │   └── zshrc/
│   ├── .zshrc              # Loader modular sanitizado
│   └── wallpapers/         # Espelha ~/wallpapers
├── packages/               # Listas de pacotes (pacman e AUR)
│   ├── aur.txt
│   ├── core.txt
│   ├── gpu-amd.txt
│   ├── gpu-nvidia.txt
│   ├── optional-shell.txt
│   └── optional-terminal.txt
├── scripts/                # Etapas modulares do instalador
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
│   └── keybindings.md      # Tabela completa de atalhos do Hyprland
└── README.md
```

## Atalhos

Consulte a referência completa em [docs/keybindings.md](docs/keybindings.md).

## Pós-instalação

- Os wallpapers `Lady.png` (padrão) e `Anime-Purple-Eyes.png` são copiados automaticamente para `~/wallpapers/`. Use `Super + W` para alternar entre eles ou adicionar os seus.
- Para GPU **NVIDIA**, certifique-se de ter o driver de kernel adequado (`nvidia-open` ou `nvidia-dkms`) instalado para o seu kernel.
- Reinicie a sessão e selecione **Hyprland**.

## Roadmap

- [x] Criação do repositório e documentação inicial
- [x] Documentar atalhos do Hyprland (`docs/keybindings.md`)
- [x] Adicionar arquivos de configuração do Hyprland e utilitários
- [x] Criar listas de pacotes (`packages/`) e instalador `.sh` em Bash puro
- [ ] Adicionar capturas de tela do setup
