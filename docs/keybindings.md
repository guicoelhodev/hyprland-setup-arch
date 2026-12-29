# Atalhos do Hyprland

Referência dos atalhos configurados em `configs/.config/hypr/hyprland.lua` (`mainMod = SUPER`).

## Apps e Utilitários

| Atalho | Ação | Dependência / Script |
| :--- | :--- | :--- |
| `Super + Enter` | Abrir terminal | `kitty` |
| `Super + D` | Launcher de aplicativos | `rofi -show drun` |
| `Super + B` | Mostrar/ocultar barra | `waybar` |
| `Super + E` | Gerenciador de arquivos | `kitty -e yazi` |
| `Super + V` | Histórico da área de transferência | `cliphist`, `rofi`, `wl-clipboard` |
| `Super + W` | Seletor de wallpaper | `~/.config/hypr/scripts/wallpaper.sh` |
| `Super + Shift + S` | Captura de área da tela (clipboard) | `grimblast` |
| `Super + N` | Ligar/desligar filtro de luz noturna | `hyprsunset` |

## Sessão

| Atalho | Ação | Dependência / Script |
| :--- | :--- | :--- |
| `Super + Shift + Esc` | Bloquear tela | `hyprlock` |
| `Super + Shift + E` | Menu de energia | `~/.config/hypr/scripts/powermenu.sh` |

## Janelas e Mouse

| Atalho | Ação |
| :--- | :--- |
| `Super + Q` | Fechar janela ativa |
| `Super + F` | Alternar tela cheia (`fullscreen`) |
| `Super + M` | Alternar maximizado (`maximized`) |
| `Super + T` | Alternar flutuante (`floating`) |
| `Super + Shift + I` | Alternar direção do split (`dwindle`) |
| `Super + Botão Esquerdo` | Mover janela |
| `Super + Botão Direito` | Redimensionar janela |

## Navegação estilo Vim (`H / J / K / L`)

| Atalho | Ação |
| :--- | :--- |
| `Super + H / J / K / L` | Mover foco (esquerda / baixo / cima / direita) |
| `Super + Ctrl + H / J / K / L` | Trocar janela de posição (`swap`) |
| `Super + Alt + H / J / K / L` | Trocar janela de posição (`swap`) |
| `Super + Shift + H / J / K / L` | Redimensionar janela (`±100px`, com repetição) |

## Workspaces (`1..9, 0` → Workspaces `1..10`)

| Atalho | Ação |
| :--- | :--- |
| `Super + 1..9, 0` | Ir para o workspace `1..10` |
| `Super + Shift + 1..9, 0` | Mover janela ativa para o workspace `1..10` |

## Teclas de Hardware (Áudio, Brilho e Mídia)

Funcionam mesmo com a tela bloqueada (`locked = true`):

| Tecla | Ação | Dependência |
| :--- | :--- | :--- |
| `XF86AudioRaiseVolume` | Aumentar volume (`+5%`, máx. 100%) | `wireplumber` (`wpctl`) |
| `XF86AudioLowerVolume` | Diminuir volume (`-5%`) | `wireplumber` (`wpctl`) |
| `XF86AudioMute` | Mutar/desmutar saída de áudio | `wireplumber` (`wpctl`) |
| `XF86AudioMicMute` | Mutar/desmutar microfone | `wireplumber` (`wpctl`) |
| `XF86MonBrightnessUp` | Aumentar brilho (`+5%`) | `brightnessctl` |
| `XF86MonBrightnessDown` | Diminuir brilho (`-5%`) | `brightnessctl` |
| `XF86AudioNext` / `Prev` | Próxima / anterior faixa | `playerctl` |
| `XF86AudioPlay` / `Pause` | Play / Pause | `playerctl` |
