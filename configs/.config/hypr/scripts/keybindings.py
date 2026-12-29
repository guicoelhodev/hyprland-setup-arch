#!/usr/bin/env python3
from ctypes import CDLL
import atexit
import os
import signal
import sys

PID_FILE = "/tmp/waybar-keybindings.pid"


def toggle_existing() -> bool:
    if not os.path.exists(PID_FILE):
        return False
    try:
        with open(PID_FILE, "r", encoding="utf-8") as f:
            pid = int(f.read().strip())
        if pid != os.getpid():
            os.kill(pid, signal.SIGTERM)
            try:
                os.remove(PID_FILE)
            except OSError:
                pass
            return True
    except (ValueError, ProcessLookupError, PermissionError):
        try:
            os.remove(PID_FILE)
        except OSError:
            pass
    return False


if toggle_existing():
    sys.exit(0)

with open(PID_FILE, "w", encoding="utf-8") as f:
    f.write(str(os.getpid()))


def cleanup_pid():
    try:
        if os.path.exists(PID_FILE):
            with open(PID_FILE, "r", encoding="utf-8") as f:
                if f.read().strip() == str(os.getpid()):
                    os.remove(PID_FILE)
    except OSError:
        pass


atexit.register(cleanup_pid)

# Must be loaded before libwayland-client via GTK4
CDLL("libgtk4-layer-shell.so")

import gi

gi.require_version("Gtk", "4.0")
gi.require_version("Gdk", "4.0")
gi.require_version("GdkPixbuf", "2.0")
gi.require_version("GLibUnix", "2.0")
gi.require_version("Gtk4LayerShell", "1.0")
from gi.repository import Gdk, GdkPixbuf, GLib, GLibUnix, Gtk, Gtk4LayerShell

# ---------------------------------------------------------------------------
# Crisp Lucide-style SVG Icon
# ---------------------------------------------------------------------------
KEYBOARD_SVG = (
    '<svg xmlns="http://www.w3.org/2000/svg" width="32" height="32" viewBox="0 0 24 24" '
    'fill="none" stroke="{color}" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">'
    '<rect x="2" y="4" width="20" height="16" rx="2" fill="{color}" fill-opacity="0.14"/>'
    '<path d="M6 8h.001M10 8h.001M14 8h.001M18 8h.001"/>'
    '<path d="M8 12h.001M12 12h.001M16 12h.001"/>'
    '<path d="M7 16h10"/>'
    '</svg>'
)


def make_keyboard_icon(color: str = "#7aa2f7", size: int = 16) -> Gtk.Image:
    loader = GdkPixbuf.PixbufLoader.new_with_type("svg")
    loader.write(KEYBOARD_SVG.format(color=color).encode("utf-8"))
    loader.close()
    texture = Gdk.Texture.new_for_pixbuf(loader.get_pixbuf())
    img = Gtk.Image.new_from_paintable(texture)
    img.set_pixel_size(size)
    img.set_valign(Gtk.Align.CENTER)
    return img


# ---------------------------------------------------------------------------
# Keybindings Data (category, accent css class, items)
# ---------------------------------------------------------------------------
KEYBINDINGS = [
    (
        "Apps & Utilitários",
        "accent-blue",
        [
            ("Terminal kitty", "Super + Enter"),
            ("Launcher rofi", "Super + D"),
            ("Mostrar/ocultar Waybar", "Super + B"),
            ("Gerenciador de arquivos yazi", "Super + E"),
            ("Histórico clipboard", "Super + V"),
            ("Seletor de wallpaper", "Super + W"),
            ("Print de área", "Super + Shift + S"),
            ("Filtro luz noturna", "Super + N"),
        ],
    ),
    (
        "Sessão",
        "accent-red",
        [
            ("Bloquear tela", "Super + Shift + Esc"),
            ("Menu de energia", "Super + Shift + E"),
        ],
    ),
    (
        "Janelas & Mouse",
        "accent-purple",
        [
            ("Fechar janela", "Super + Q"),
            ("Tela cheia", "Super + F"),
            ("Maximizar", "Super + M"),
            ("Alternar flutuante", "Super + T"),
            ("Alternar split", "Super + Shift + I"),
            ("Mover janela", "Super + Botão Esq."),
            ("Redimensionar", "Super + Botão Dir."),
        ],
    ),
    (
        "Navegação Vim",
        "accent-green",
        [
            ("Mover foco", "Super + H/J/K/L"),
            ("Trocar janela", "Super + Ctrl/Alt + H/J/K/L"),
            ("Redimensionar janela", "Super + Shift + H/J/K/L"),
        ],
    ),
    (
        "Workspaces",
        "accent-cyan",
        [
            ("Ir para workspace 1..10", "Super + 1..9, 0"),
            ("Mover janela para workspace", "Super + Shift + 1..9, 0"),
        ],
    ),
    (
        "Hardware",
        "accent-yellow",
        [
            ("Áudio wpctl", "Volume +/- / Mute / Mic"),
            ("Brilho brightnessctl", "Brilho +/-"),
            ("Mídia playerctl", "Play / Pause / Next / Prev"),
        ],
    ),
]

# ---------------------------------------------------------------------------
# Tokyo Night Palette & CSS (matching syswidget.py)
# ---------------------------------------------------------------------------
CSS = b"""
window {
    background-color: transparent;
    color: #c0caf5;
    font-family: "FiraCode Nerd Font", "JetBrainsMono Nerd Font", monospace;
    font-size: 12px;
}

.kb-card {
    background-color: rgba(26, 27, 38, 0.94);
    border: 1px solid #414868;
    border-radius: 12px;
    padding: 14px 16px;
}

.header-icon-chip {
    background-color: rgba(122, 162, 247, 0.14);
    border-radius: 8px;
    padding: 5px;
}

.kb-title {
    color: #c0caf5;
    font-size: 13px;
    font-weight: 700;
}

.kb-subtitle {
    color: #565f89;
    font-size: 10px;
}

.kb-close-btn {
    background-color: rgba(36, 40, 59, 0.78);
    color: #565f89;
    border: none;
    border-radius: 6px;
    padding: 3px 8px;
    font-size: 13px;
    min-width: 24px;
    min-height: 24px;
    transition: background-color 150ms ease, color 150ms ease;
}

.kb-close-btn:hover {
    background-color: rgba(247, 118, 142, 0.2);
    color: #f7768e;
}

.kb-sep {
    background-color: #292e42;
    min-height: 1px;
    margin: 10px 0px;
}

.kb-search {
    background-color: rgba(36, 40, 59, 0.78);
    color: #c0caf5;
    border: 1px solid #292e42;
    border-radius: 8px;
    padding: 4px 10px;
    margin-bottom: 10px;
    min-height: 30px;
    font-size: 11px;
    transition: border-color 150ms ease;
}

.kb-search:focus {
    border-color: #7aa2f7;
}

.kb-section {
    background-color: rgba(36, 40, 59, 0.45);
    border: 1px solid #292e42;
    border-radius: 8px;
    padding: 8px 10px;
    margin-bottom: 8px;
}

.kb-section-title {
    font-size: 10px;
    font-weight: 700;
    letter-spacing: 0.4px;
    margin-bottom: 5px;
}

.accent-blue { color: #7aa2f7; }
.accent-purple { color: #bb9af7; }
.accent-cyan { color: #7dcfff; }
.accent-green { color: #9ece6a; }
.accent-yellow { color: #e0af68; }
.accent-red { color: #f7768e; }

.kb-row {
    padding: 3px 0px;
}

.kb-desc {
    color: #a9b1d6;
    font-size: 11px;
}

.kb-key {
    background-color: #1a1b26;
    color: #c0caf5;
    border: 1px solid #3b4261;
    border-radius: 6px;
    padding: 2px 8px;
    font-size: 11px;
    font-weight: 600;
}

.kb-empty {
    color: #565f89;
    font-size: 11px;
    padding: 20px 0px;
}

scrollbar {
    background-color: transparent;
    border: none;
}

scrollbar slider {
    background-color: #3b4261;
    border-radius: 4px;
    min-width: 4px;
    margin-left: 4px;
}

scrollbar slider:hover {
    background-color: #7aa2f7;
}
"""


class KeybindingsApp(Gtk.Application):
    def __init__(self):
        super().__init__(application_id="dev.guicoelho.WaybarKeybindings")
        self.win = None
        self.sections = []
        self.empty_label = None

    def _on_search_changed(self, entry: Gtk.Entry):
        query = entry.get_text().strip().lower()
        total_visible = 0

        for section_box, rows in self.sections:
            section_visible = 0
            for row_widget, search_blob in rows:
                match = (not query) or (query in search_blob)
                row_widget.set_visible(match)
                if match:
                    section_visible += 1
            section_box.set_visible(section_visible > 0)
            total_visible += section_visible

        if self.empty_label is not None:
            self.empty_label.set_visible(total_visible == 0)

    def do_activate(self):
        if self.win is not None:
            self.win.present()
            return

        provider = Gtk.CssProvider()
        provider.load_from_data(CSS)
        Gtk.StyleContext.add_provider_for_display(
            Gdk.Display.get_default(),
            provider,
            Gtk.STYLE_PROVIDER_PRIORITY_APPLICATION,
        )

        win = Gtk.ApplicationWindow(application=self)
        win.set_title("Atalhos do Hyprland")
        win.set_resizable(False)
        win.set_decorated(False)
        win.set_default_size(500, 540)
        self.win = win

        Gtk4LayerShell.init_for_window(win)
        Gtk4LayerShell.set_layer(win, Gtk4LayerShell.Layer.OVERLAY)
        Gtk4LayerShell.set_namespace(win, "waybar-keybindings")
        Gtk4LayerShell.set_anchor(win, Gtk4LayerShell.Edge.TOP, True)
        Gtk4LayerShell.set_margin(win, Gtk4LayerShell.Edge.TOP, 6)
        Gtk4LayerShell.set_keyboard_mode(win, Gtk4LayerShell.KeyboardMode.ON_DEMAND)

        card = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=0)
        card.add_css_class("kb-card")
        card.set_size_request(500, 540)
        win.set_child(card)

        header = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=10)
        header.set_valign(Gtk.Align.CENTER)

        icon_chip = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL)
        icon_chip.add_css_class("header-icon-chip")
        icon_chip.set_valign(Gtk.Align.CENTER)
        icon_chip.append(make_keyboard_icon("#7aa2f7", 16))
        header.append(icon_chip)

        header_text = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=1)
        header_text.set_hexpand(True)
        header_text.set_valign(Gtk.Align.CENTER)

        lbl_title = Gtk.Label(label="Atalhos do Hyprland", xalign=0)
        lbl_title.add_css_class("kb-title")
        lbl_sub = Gtk.Label(label="Super = tecla Windows · Esc para fechar", xalign=0)
        lbl_sub.add_css_class("kb-subtitle")

        header_text.append(lbl_title)
        header_text.append(lbl_sub)
        header.append(header_text)

        btn_close = Gtk.Button(label="×")
        btn_close.add_css_class("kb-close-btn")
        btn_close.set_valign(Gtk.Align.CENTER)
        btn_close.connect("clicked", lambda _b: self.quit())
        header.append(btn_close)

        card.append(header)

        sep = Gtk.Separator(orientation=Gtk.Orientation.HORIZONTAL)
        sep.add_css_class("kb-sep")
        card.append(sep)

        search = Gtk.Entry()
        search.set_placeholder_text("filtrar atalho...")
        search.add_css_class("kb-search")
        search.connect("changed", self._on_search_changed)
        card.append(search)

        scrolled = Gtk.ScrolledWindow()
        scrolled.set_policy(Gtk.PolicyType.NEVER, Gtk.PolicyType.AUTOMATIC)
        scrolled.set_vexpand(True)
        card.append(scrolled)

        content = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=0)
        scrolled.set_child(content)

        for category, accent_class, items in KEYBINDINGS:
            section_box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=2)
            section_box.add_css_class("kb-section")

            cat_label = Gtk.Label(label=category.upper(), xalign=0)
            cat_label.add_css_class("kb-section-title")
            cat_label.add_css_class(accent_class)
            section_box.append(cat_label)

            rows = []
            for desc, keys in items:
                row = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=12)
                row.add_css_class("kb-row")

                lbl_desc = Gtk.Label(label=desc, xalign=0)
                lbl_desc.add_css_class("kb-desc")
                lbl_desc.set_hexpand(True)
                lbl_desc.set_valign(Gtk.Align.CENTER)

                lbl_key = Gtk.Label(label=keys, xalign=0.5)
                lbl_key.add_css_class("kb-key")
                lbl_key.set_valign(Gtk.Align.CENTER)

                row.append(lbl_desc)
                row.append(lbl_key)
                section_box.append(row)
                rows.append((row, f"{keys} {desc} {category}".lower()))

            content.append(section_box)
            self.sections.append((section_box, rows))

        self.empty_label = Gtk.Label(label="Nenhum atalho encontrado.")
        self.empty_label.add_css_class("kb-empty")
        self.empty_label.set_visible(False)
        content.append(self.empty_label)

        # Close on Escape
        key_ctrl = Gtk.EventControllerKey()

        def on_key(_ctrl, keyval, _keycode, _state):
            if keyval == Gdk.KEY_Escape:
                self.quit()
                return True
            return False

        key_ctrl.connect("key-pressed", on_key)
        win.add_controller(key_ctrl)

        # Clean exit on SIGTERM (toggle)
        GLibUnix.signal_add(
            GLib.PRIORITY_DEFAULT,
            signal.SIGTERM,
            lambda: (self.quit(), GLib.SOURCE_REMOVE)[1],
        )

        win.present()
        search.grab_focus()


if __name__ == "__main__":
    app = KeybindingsApp()
    app.run(None)
