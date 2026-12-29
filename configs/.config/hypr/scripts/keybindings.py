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
gi.require_version("GLibUnix", "2.0")
gi.require_version("Gtk4LayerShell", "1.0")
from gi.repository import Gdk, GLib, GLibUnix, Gtk, Gtk4LayerShell

KEYBINDINGS = [
    (
        "Apps & Utilitários",
        [
            ("Super + Enter", "Terminal kitty"),
            ("Super + D", "Launcher rofi"),
            ("Super + B", "Mostrar/ocultar Waybar"),
            ("Super + E", "Gerenciador de arquivos yazi"),
            ("Super + V", "Histórico clipboard"),
            ("Super + W", "Seletor de wallpaper"),
            ("Super + Shift + S", "Print de área"),
            ("Super + N", "Filtro luz noturna"),
        ],
    ),
    (
        "Sessão",
        [
            ("Super + Shift + Esc", "Bloquear tela"),
            ("Super + Shift + E", "Menu de energia"),
        ],
    ),
    (
        "Janelas & Mouse",
        [
            ("Super + Q", "Fechar janela"),
            ("Super + F", "Tela cheia"),
            ("Super + M", "Maximizar"),
            ("Super + T", "Alternar flutuante"),
            ("Super + Shift + I", "Alternar split"),
            ("Super + Botão Esq.", "Mover janela"),
            ("Super + Botão Dir.", "Redimensionar"),
        ],
    ),
    (
        "Navegação Vim",
        [
            ("Super + H/J/K/L", "Mover foco"),
            ("Super + Ctrl/Alt + H/J/K/L", "Trocar janela"),
            ("Super + Shift + H/J/K/L", "Redimensionar janela"),
        ],
    ),
    (
        "Workspaces",
        [
            ("Super + 1..9, 0", "Ir para workspace 1..10"),
            ("Super + Shift + 1..9, 0", "Mover janela para workspace"),
        ],
    ),
    (
        "Hardware",
        [
            ("Volume +/- / Mute / Mic", "Áudio wpctl"),
            ("Brilho +/-", "Brilho brightnessctl"),
            ("Play / Pause / Next / Prev", "Mídia playerctl"),
        ],
    ),
]

CSS = b"""
window {
    background-color: #0d0f12;
    color: #e6edf3;
    border: 1px solid #a6e3ff;
    border-radius: 0px;
    font-family: "JetBrainsMono Nerd Font", monospace;
    font-size: 12px;
}

.kb-root {
    padding: 14px 16px;
}

.kb-title {
    color: #e6edf3;
    font-size: 14px;
    font-weight: 700;
}

.kb-subtitle {
    color: #8b949e;
    font-size: 11px;
}

.kb-close-btn {
    background-color: #161b22;
    color: #8b949e;
    border: 1px solid #2a2f3a;
    border-radius: 0px;
    padding: 3px 8px;
    font-size: 12px;
    min-height: 0px;
}

.kb-close-btn:hover {
    background-color: #ff7b72;
    color: #0d0f12;
    border-color: #ff7b72;
}

.kb-sep {
    background-color: #2a2f3a;
    min-height: 1px;
    margin: 10px 0px;
}

.kb-search {
    background-color: #161b22;
    color: #e6edf3;
    border: 1px solid #2a2f3a;
    border-radius: 0px;
    padding: 6px 10px;
    margin-bottom: 10px;
    font-size: 12px;
}

.kb-search:focus {
    border-color: #a6e3ff;
}

.kb-section-title {
    color: #a6e3ff;
    font-size: 11px;
    font-weight: 700;
    margin-top: 8px;
    margin-bottom: 4px;
}

.kb-section-title-first {
    margin-top: 0px;
}

.kb-row {
    padding: 3px 0px;
}

.kb-key {
    background-color: #161b22;
    color: #e6edf3;
    border: 1px solid #2a2f3a;
    padding: 2px 8px;
    font-size: 11px;
}

.kb-desc {
    color: #c9d1d9;
    font-size: 11px;
}

.kb-empty {
    color: #8b949e;
    font-size: 11px;
    padding: 16px 0px;
}

scrollbar slider {
    background-color: #2a2f3a;
    border-radius: 0px;
    min-width: 4px;
}

scrollbar slider:hover {
    background-color: #a6e3ff;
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
        win.set_default_size(520, 520)
        self.win = win

        Gtk4LayerShell.init_for_window(win)
        Gtk4LayerShell.set_layer(win, Gtk4LayerShell.Layer.OVERLAY)
        Gtk4LayerShell.set_namespace(win, "waybar-keybindings")
        Gtk4LayerShell.set_anchor(win, Gtk4LayerShell.Edge.TOP, True)
        Gtk4LayerShell.set_anchor(win, Gtk4LayerShell.Edge.RIGHT, True)
        Gtk4LayerShell.set_margin(win, Gtk4LayerShell.Edge.TOP, 6)
        Gtk4LayerShell.set_margin(win, Gtk4LayerShell.Edge.RIGHT, 8)
        Gtk4LayerShell.set_keyboard_mode(win, Gtk4LayerShell.KeyboardMode.ON_DEMAND)

        root = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=0)
        root.add_css_class("kb-root")
        root.set_size_request(520, 520)
        win.set_child(root)

        header = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=8)
        header_left = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=2)
        header_left.set_hexpand(True)

        lbl_title = Gtk.Label(label="Atalhos do Hyprland", xalign=0)
        lbl_title.add_css_class("kb-title")
        lbl_sub = Gtk.Label(label="Super = tecla Windows", xalign=0)
        lbl_sub.add_css_class("kb-subtitle")

        header_left.append(lbl_title)
        header_left.append(lbl_sub)
        header.append(header_left)

        btn_close = Gtk.Button(label="×")
        btn_close.add_css_class("kb-close-btn")
        btn_close.set_valign(Gtk.Align.CENTER)
        btn_close.connect("clicked", lambda _b: self.quit())
        header.append(btn_close)

        root.append(header)

        sep = Gtk.Separator(orientation=Gtk.Orientation.HORIZONTAL)
        sep.add_css_class("kb-sep")
        root.append(sep)

        search = Gtk.Entry()
        search.set_placeholder_text("filtrar atalho...")
        search.add_css_class("kb-search")
        search.connect("changed", self._on_search_changed)
        root.append(search)

        scrolled = Gtk.ScrolledWindow()
        scrolled.set_policy(Gtk.PolicyType.NEVER, Gtk.PolicyType.AUTOMATIC)
        scrolled.set_vexpand(True)
        root.append(scrolled)

        content = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=4)
        scrolled.set_child(content)

        for idx, (category, items) in enumerate(KEYBINDINGS):
            section_box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=2)
            cat_label = Gtk.Label(label=category.upper(), xalign=0)
            cat_label.add_css_class("kb-section-title")
            if idx == 0:
                cat_label.add_css_class("kb-section-title-first")
            section_box.append(cat_label)

            rows = []
            for keys, desc in items:
                row = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=12)
                row.add_css_class("kb-row")

                lbl_key = Gtk.Label(label=keys, xalign=0)
                lbl_key.add_css_class("kb-key")
                lbl_key.set_size_request(210, -1)

                lbl_desc = Gtk.Label(label=desc, xalign=0)
                lbl_desc.add_css_class("kb-desc")
                lbl_desc.set_hexpand(True)

                row.append(lbl_key)
                row.append(lbl_desc)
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
