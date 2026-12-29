#!/usr/bin/env python3
from ctypes import CDLL
import atexit
import hashlib
import os
import signal
import subprocess
import sys
import threading
import urllib.request

PID_FILE = "/tmp/waybar-spotifast-popover.pid"
ART_CACHE_DIR = "/tmp/spotifast-art-cache"
PLAYER = "spotifast"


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
from gi.repository import Gdk, GdkPixbuf, GLib, GLibUnix, Gtk, Gtk4LayerShell, Pango

CSS = """
window.popover-backdrop {
    background-color: transparent;
    background-image: none;
}

.card {
    background-color: rgba(26, 27, 38, 0.97);
    background-image: none;
    border: 1px solid #292e42;
    border-radius: 16px;
    padding: 12px 14px;
    color: #c0caf5;
    font-family: "JetBrainsMono Nerd Font", monospace;
    box-shadow: 0 10px 26px rgba(0, 0, 0, 0.48);
}

button.header-btn {
    background-color: transparent;
    background-image: none;
    border: none;
    box-shadow: none;
    padding: 0;
    margin: 0;
    border-radius: 10px;
}

button.header-btn:hover {
    background-color: rgba(41, 46, 66, 0.45);
}

.art-frame {
    border-radius: 10px;
    background-color: #24283b;
}

.art-placeholder {
    color: #1db954;
    font-size: 20px;
}

.track-title {
    color: #c0caf5;
    font-size: 12.5px;
    font-weight: 700;
}

.track-artist {
    color: #7aa2f7;
    font-size: 11px;
    font-weight: 500;
}

button.ctrl-btn {
    background-color: transparent;
    background-image: none;
    border: none;
    box-shadow: none;
    color: #a9b1d6;
    border-radius: 999px;
    min-width: 28px;
    min-height: 28px;
    padding: 0;
    font-size: 14px;
    transition: background-color 120ms ease, color 120ms ease;
}

button.ctrl-btn:hover {
    background-color: #24283b;
    color: #c0caf5;
}

button.ctrl-btn:active {
    background-color: #292e42;
}

button.play-btn {
    background-color: #1db954;
    background-image: none;
    border: none;
    box-shadow: none;
    color: #1a1b26;
    border-radius: 999px;
    min-width: 32px;
    min-height: 32px;
    padding: 0;
    font-size: 15px;
    font-weight: 700;
    transition: background-color 120ms ease;
}

button.play-btn:hover {
    background-color: #1ed760;
}

button.play-btn:active {
    background-color: #1aa34a;
}

button.vol-icon-btn {
    background-color: transparent;
    background-image: none;
    border: none;
    box-shadow: none;
    color: #7dcfff;
    font-size: 14px;
    min-width: 22px;
    min-height: 22px;
    padding: 0;
    border-radius: 999px;
}

button.vol-icon-btn:hover {
    background-color: #24283b;
    color: #c0caf5;
}

button.vol-icon-btn.muted {
    color: #f7768e;
}

scale.volume-scale {
    padding: 2px 0;
    min-width: 68px;
}

scale.volume-scale trough {
    background-color: #292e42;
    background-image: none;
    border: none;
    border-radius: 999px;
    min-height: 4px;
}

scale.volume-scale highlight {
    background-color: #7aa2f7;
    background-image: none;
    border: none;
    border-radius: 999px;
    min-height: 4px;
}

scale.volume-scale slider {
    background-color: #c0caf5;
    background-image: none;
    border: none;
    box-shadow: none;
    border-radius: 999px;
    min-width: 10px;
    min-height: 10px;
    margin: -3px 0;
}

.vol-pct {
    color: #565f89;
    font-size: 10px;
    min-width: 28px;
}

button.launch-btn {
    background-color: #1db954;
    background-image: none;
    color: #1a1b26;
    border: none;
    box-shadow: none;
    border-radius: 10px;
    padding: 6px 12px;
    font-size: 11px;
    font-weight: 700;
}

button.launch-btn:hover {
    background-color: #1ed760;
}
"""


def run_playerctl(*args: str) -> tuple[int, str]:
    try:
        res = subprocess.run(
            ["playerctl", "-p", PLAYER, *args],
            capture_output=True,
            text=True,
            timeout=1.0,
        )
        return res.returncode, res.stdout.strip()
    except Exception:
        return 1, ""


def get_player_state() -> dict:
    rc, status = run_playerctl("status")
    if rc != 0 or not status:
        return {"online": False}

    fmt = "{{title}}\t{{artist}}\t{{mpris:artUrl}}"
    rc_meta, meta_out = run_playerctl("metadata", "--format", fmt)
    title, artist, art_url = "", "", ""
    if rc_meta == 0 and meta_out:
        parts = meta_out.split("\t")
        while len(parts) < 3:
            parts.append("")
        title, artist, art_url = parts[:3]

    _, vol_out = run_playerctl("volume")
    try:
        volume = min(1.0, max(0.0, float(vol_out)))
    except ValueError:
        volume = 0.7

    return {
        "online": True,
        "status": status,
        "title": title or "Sem título",
        "artist": artist or "Artista desconhecido",
        "art_url": art_url,
        "volume": volume,
    }


def download_art(url: str) -> str | None:
    if not url:
        return None
    if url.startswith("file://"):
        path = url[7:]
        return path if os.path.exists(path) else None

    os.makedirs(ART_CACHE_DIR, exist_ok=True)
    key = hashlib.sha1(url.encode("utf-8")).hexdigest()
    target = os.path.join(ART_CACHE_DIR, f"{key}.img")
    if os.path.exists(target) and os.path.getsize(target) > 0:
        return target

    try:
        req = urllib.request.Request(url, headers={"User-Agent": "SpotifastPopover/1.0"})
        with urllib.request.urlopen(req, timeout=3.0) as resp:
            data = resp.read()
        tmp = f"{target}.tmp"
        with open(tmp, "wb") as f:
            f.write(data)
        os.replace(tmp, target)
        return target
    except Exception:
        return None


class SpotifastPopover(Gtk.Application):
    def __init__(self):
        super().__init__(application_id="dev.guicoelho.SpotifastPopover")
        self.window = None
        self.card = None
        self.current_art_url = None
        self.updating_ui = False
        self.last_nonzero_vol = 0.7
        self.vol_timer_id = None
        self.pending_vol = None

    def do_activate(self):
        provider = Gtk.CssProvider()
        provider.load_from_data(CSS.encode("utf-8"))
        Gtk.StyleContext.add_provider_for_display(
            Gdk.Display.get_default(),
            provider,
            Gtk.STYLE_PROVIDER_PRIORITY_USER,
        )

        win = Gtk.ApplicationWindow(application=self)
        win.add_css_class("popover-backdrop")
        win.set_decorated(False)
        self.window = win

        Gtk4LayerShell.init_for_window(win)
        Gtk4LayerShell.set_namespace(win, "spotifast-popover")
        Gtk4LayerShell.set_layer(win, Gtk4LayerShell.Layer.TOP)
        Gtk4LayerShell.set_anchor(win, Gtk4LayerShell.Edge.TOP, True)
        Gtk4LayerShell.set_anchor(win, Gtk4LayerShell.Edge.BOTTOM, True)
        Gtk4LayerShell.set_anchor(win, Gtk4LayerShell.Edge.LEFT, True)
        Gtk4LayerShell.set_anchor(win, Gtk4LayerShell.Edge.RIGHT, True)
        Gtk4LayerShell.set_keyboard_mode(win, Gtk4LayerShell.KeyboardMode.ON_DEMAND)

        key_ctrl = Gtk.EventControllerKey()
        key_ctrl.connect("key-pressed", self.on_key_pressed)
        win.add_controller(key_ctrl)

        backdrop = Gtk.Box()
        backdrop.set_hexpand(True)
        backdrop.set_vexpand(True)
        win.set_child(backdrop)

        click_outside = Gtk.GestureClick()
        click_outside.connect("pressed", self.on_backdrop_clicked)
        backdrop.add_controller(click_outside)

        card = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=10)
        card.add_css_class("card")
        card.set_size_request(268, -1)
        card.set_halign(Gtk.Align.END)
        card.set_valign(Gtk.Align.START)
        card.set_hexpand(True)
        card.set_vexpand(True)
        card.set_margin_top(8)
        card.set_margin_end(14)
        self.card = card
        backdrop.append(card)

        # Row 1: clickable compact track header (click brings Spotifast forward)
        header_btn = Gtk.Button()
        header_btn.add_css_class("header-btn")
        header_btn.set_tooltip_text("Abrir Spotifast")
        header_btn.connect("clicked", self.on_show_spotifast)
        card.append(header_btn)

        top_row = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=10)
        header_btn.set_child(top_row)

        art_frame = Gtk.Box()
        art_frame.add_css_class("art-frame")
        art_frame.set_overflow(Gtk.Overflow.HIDDEN)
        art_frame.set_size_request(46, 46)
        art_frame.set_halign(Gtk.Align.CENTER)
        art_frame.set_valign(Gtk.Align.CENTER)
        top_row.append(art_frame)

        self.art_stack = Gtk.Stack()
        self.art_stack.set_size_request(46, 46)
        art_frame.append(self.art_stack)

        placeholder = Gtk.Label(label="󰓇")
        placeholder.add_css_class("art-placeholder")
        self.art_stack.add_named(placeholder, "placeholder")

        self.art_image = Gtk.Image()
        self.art_image.set_pixel_size(46)
        self.art_stack.add_named(self.art_image, "image")
        self.art_stack.set_visible_child_name("placeholder")

        info_col = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=2)
        info_col.set_hexpand(True)
        info_col.set_valign(Gtk.Align.CENTER)
        top_row.append(info_col)

        self.title_label = Gtk.Label(label="Carregando...")
        self.title_label.add_css_class("track-title")
        self.title_label.set_xalign(0)
        self.title_label.set_ellipsize(Pango.EllipsizeMode.END)
        self.title_label.set_max_width_chars(21)
        info_col.append(self.title_label)

        self.artist_label = Gtk.Label(label="")
        self.artist_label.add_css_class("track-artist")
        self.artist_label.set_xalign(0)
        self.artist_label.set_ellipsize(Pango.EllipsizeMode.END)
        self.artist_label.set_max_width_chars(23)
        info_col.append(self.artist_label)

        # Row 2: playback controls + volume slider on the same line
        self.bottom_row = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=12)
        self.bottom_row.set_valign(Gtk.Align.CENTER)
        card.append(self.bottom_row)

        controls_box = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=4)
        controls_box.set_valign(Gtk.Align.CENTER)
        self.bottom_row.append(controls_box)

        self.prev_btn = Gtk.Button(label="󰒮")
        self.prev_btn.add_css_class("ctrl-btn")
        self.prev_btn.connect("clicked", lambda *_: self.send_cmd("previous"))
        controls_box.append(self.prev_btn)

        self.play_btn = Gtk.Button(label="󰏤")
        self.play_btn.add_css_class("play-btn")
        self.play_btn.connect("clicked", lambda *_: self.send_cmd("play-pause"))
        controls_box.append(self.play_btn)

        self.next_btn = Gtk.Button(label="󰒭")
        self.next_btn.add_css_class("ctrl-btn")
        self.next_btn.connect("clicked", lambda *_: self.send_cmd("next"))
        controls_box.append(self.next_btn)

        volume_box = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=5)
        volume_box.set_hexpand(True)
        volume_box.set_halign(Gtk.Align.END)
        volume_box.set_valign(Gtk.Align.CENTER)
        self.bottom_row.append(volume_box)

        self.vol_icon_btn = Gtk.Button(label="󰕾")
        self.vol_icon_btn.add_css_class("vol-icon-btn")
        self.vol_icon_btn.connect("clicked", self.on_toggle_mute)
        volume_box.append(self.vol_icon_btn)

        self.volume_scale = Gtk.Scale.new_with_range(Gtk.Orientation.HORIZONTAL, 0, 100, 1)
        self.volume_scale.add_css_class("volume-scale")
        self.volume_scale.set_draw_value(False)
        self.volume_scale.set_size_request(72, -1)
        self.volume_scale.connect("value-changed", self.on_volume_changed)
        volume_box.append(self.volume_scale)

        self.vol_pct_label = Gtk.Label(label="70%")
        self.vol_pct_label.add_css_class("vol-pct")
        self.vol_pct_label.set_xalign(1)
        volume_box.append(self.vol_pct_label)

        # Offline fallback
        self.launch_btn = Gtk.Button(label="Abrir Spotifast")
        self.launch_btn.add_css_class("launch-btn")
        self.launch_btn.set_visible(False)
        self.launch_btn.connect("clicked", self.on_show_spotifast)
        card.append(self.launch_btn)

        GLibUnix.signal_add(GLib.PRIORITY_DEFAULT, signal.SIGTERM, self.on_sigterm)
        GLibUnix.signal_add(GLib.PRIORITY_DEFAULT, signal.SIGINT, self.on_sigterm)

        self.refresh_state()
        GLib.timeout_add(700, self.refresh_state)

        win.present()

    def on_sigterm(self):
        self.quit()
        return GLib.SOURCE_REMOVE

    def on_key_pressed(self, _ctrl, keyval, _keycode, _state):
        if keyval == Gdk.KEY_Escape:
            self.quit()
            return True
        return False

    def on_backdrop_clicked(self, gesture, _n_press, x, y):
        widget = gesture.get_widget()
        picked = widget.pick(x, y, Gtk.PickFlags.DEFAULT)
        if picked is None or (not picked.is_ancestor(self.card) and picked is not self.card):
            self.quit()

    def send_cmd(self, cmd: str):
        def worker():
            run_playerctl(cmd)
            GLib.idle_add(self.refresh_state)

        threading.Thread(target=worker, daemon=True).start()

    def on_volume_changed(self, scale):
        if self.updating_ui:
            return
        pct = int(round(scale.get_value()))
        self.update_volume_visuals(pct)
        self.pending_vol = pct / 100.0
        if self.pending_vol > 0:
            self.last_nonzero_vol = self.pending_vol
        if self.vol_timer_id is None:
            self.vol_timer_id = GLib.timeout_add(45, self.flush_volume)

    def flush_volume(self):
        self.vol_timer_id = None
        if self.pending_vol is not None:
            val = self.pending_vol
            self.pending_vol = None
            threading.Thread(
                target=lambda: run_playerctl("volume", f"{val:.2f}"),
                daemon=True,
            ).start()
        return GLib.SOURCE_REMOVE

    def on_toggle_mute(self, _btn):
        cur = self.volume_scale.get_value() / 100.0
        if cur > 0.01:
            self.last_nonzero_vol = cur
            new_vol = 0.0
        else:
            new_vol = self.last_nonzero_vol if self.last_nonzero_vol > 0.05 else 0.7
        self.updating_ui = True
        self.volume_scale.set_value(round(new_vol * 100))
        self.update_volume_visuals(int(round(new_vol * 100)))
        self.updating_ui = False
        threading.Thread(
            target=lambda: run_playerctl("volume", f"{new_vol:.2f}"),
            daemon=True,
        ).start()

    def update_volume_visuals(self, pct: int):
        self.vol_pct_label.set_label(f"{pct}%")
        self.vol_icon_btn.remove_css_class("muted")
        if pct == 0:
            self.vol_icon_btn.set_label("󰖁")
            self.vol_icon_btn.add_css_class("muted")
        elif pct < 35:
            self.vol_icon_btn.set_label("󰕿")
        elif pct < 70:
            self.vol_icon_btn.set_label("󰖀")
        else:
            self.vol_icon_btn.set_label("󰕾")

    def on_show_spotifast(self, _btn):
        subprocess.Popen(
            ["spotifast", "show"],
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL,
            start_new_session=True,
        )
        self.quit()

    def load_art_async(self, url: str):
        def worker():
            path = download_art(url)
            GLib.idle_add(self.apply_art, url, path)

        threading.Thread(target=worker, daemon=True).start()

    def apply_art(self, url: str, path: str | None):
        if url != self.current_art_url:
            return False
        if path and os.path.exists(path):
            try:
                pixbuf = GdkPixbuf.Pixbuf.new_from_file_at_scale(path, 46, 46, False)
                texture = Gdk.Texture.new_for_pixbuf(pixbuf)
                self.art_image.set_from_paintable(texture)
                self.art_stack.set_visible_child_name("image")
                return False
            except Exception:
                pass
        self.art_stack.set_visible_child_name("placeholder")
        return False

    def refresh_state(self):
        state = get_player_state()
        self.updating_ui = True
        try:
            if not state["online"]:
                self.title_label.set_label("Spotifast parado")
                self.artist_label.set_label("Clique para abrir")
                self.art_stack.set_visible_child_name("placeholder")
                self.current_art_url = None
                self.bottom_row.set_visible(False)
                self.launch_btn.set_visible(True)
                return True

            self.bottom_row.set_visible(True)
            self.launch_btn.set_visible(False)

            playing = state["status"].lower() == "playing"
            self.play_btn.set_label("󰏤" if playing else "󰐊")

            self.title_label.set_label(state["title"])
            self.artist_label.set_label(state["artist"])

            if self.vol_timer_id is None:
                pct = int(round(state["volume"] * 100))
                if state["volume"] > 0.01:
                    self.last_nonzero_vol = state["volume"]
                self.volume_scale.set_value(pct)
                self.update_volume_visuals(pct)

            art_url = state["art_url"]
            if art_url != self.current_art_url:
                self.current_art_url = art_url
                if art_url:
                    self.load_art_async(art_url)
                else:
                    self.art_stack.set_visible_child_name("placeholder")
        finally:
            self.updating_ui = False
        return True


if __name__ == "__main__":
    app = SpotifastPopover()
    app.run(None)
