#!/usr/bin/env python3
from ctypes import CDLL
import atexit
import os
import signal
import sys

PID_FILE = "/tmp/waybar-calendar.pid"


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

WEEKDAYS = [
    "Segunda-feira",
    "Terça-feira",
    "Quarta-feira",
    "Quinta-feira",
    "Sexta-feira",
    "Sábado",
    "Domingo",
]

MONTHS = [
    "",
    "janeiro",
    "fevereiro",
    "março",
    "abril",
    "maio",
    "junho",
    "julho",
    "agosto",
    "setembro",
    "outubro",
    "novembro",
    "dezembro",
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

.cal-root {
    padding: 14px 16px;
}

.cal-weekday {
    color: #8b949e;
    font-size: 11px;
}

.cal-date {
    color: #e6edf3;
    font-size: 15px;
    font-weight: 700;
}

.cal-today-btn,
.cal-close-btn {
    background-color: #161b22;
    color: #a6e3ff;
    border: 1px solid #2a2f3a;
    border-radius: 0px;
    padding: 3px 10px;
    font-size: 11px;
    min-height: 0px;
}

.cal-close-btn {
    color: #8b949e;
    padding: 3px 8px;
}

.cal-today-btn:hover {
    background-color: #a6e3ff;
    color: #0d0f12;
}

.cal-close-btn:hover {
    background-color: #ff7b72;
    color: #0d0f12;
    border-color: #ff7b72;
}

.cal-sep {
    background-color: #2a2f3a;
    min-height: 1px;
    margin: 10px 0px;
}

calendar {
    background-color: transparent;
    color: #e6edf3;
    border: none;
    border-radius: 0px;
    padding: 2px;
}

calendar > header {
    background-color: transparent;
    border: none;
    margin-bottom: 6px;
}

calendar > header > button {
    background-color: transparent;
    color: #c9d1d9;
    border: none;
    border-radius: 0px;
    min-width: 24px;
    min-height: 24px;
}

calendar > header > button:hover {
    background-color: #161b22;
    color: #a6e3ff;
}

calendar > grid > label.day-name {
    color: #8b949e;
    font-size: 11px;
    padding: 2px 4px;
}

calendar > grid > label.day-number {
    border-radius: 0px;
    padding: 4px 6px;
    color: #c9d1d9;
}

calendar > grid > label.day-number:hover {
    background-color: #161b22;
    color: #e6edf3;
}

calendar > grid > label.day-number.other-month {
    color: #484f58;
}

calendar > grid > label.day-number.today {
    color: #a6e3ff;
    font-weight: 700;
    border-bottom: 2px solid #a6e3ff;
}

calendar > grid > label.day-number:selected {
    background-color: #a6e3ff;
    color: #0d0f12;
    font-weight: 700;
}
"""


class CalendarApp(Gtk.Application):
    def __init__(self):
        super().__init__(application_id="dev.guicoelho.WaybarCalendar")
        self.win = None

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
        win.set_title("Calendário")
        win.set_resizable(False)
        win.set_decorated(False)
        self.win = win

        Gtk4LayerShell.init_for_window(win)
        Gtk4LayerShell.set_layer(win, Gtk4LayerShell.Layer.OVERLAY)
        Gtk4LayerShell.set_namespace(win, "waybar-calendar")
        Gtk4LayerShell.set_anchor(win, Gtk4LayerShell.Edge.TOP, True)
        Gtk4LayerShell.set_margin(win, Gtk4LayerShell.Edge.TOP, 0)
        Gtk4LayerShell.set_keyboard_mode(win, Gtk4LayerShell.KeyboardMode.ON_DEMAND)

        root = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=0)
        root.add_css_class("cal-root")
        win.set_child(root)

        now = GLib.DateTime.new_now_local()
        weekday = WEEKDAYS[now.get_day_of_week() - 1]
        date_text = f"{now.get_day_of_month()} de {MONTHS[now.get_month()]} de {now.get_year()}"

        header = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=8)
        header_left = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=2)
        header_left.set_hexpand(True)

        lbl_wd = Gtk.Label(label=weekday, xalign=0)
        lbl_wd.add_css_class("cal-weekday")
        lbl_dt = Gtk.Label(label=date_text, xalign=0)
        lbl_dt.add_css_class("cal-date")

        header_left.append(lbl_wd)
        header_left.append(lbl_dt)
        header.append(header_left)

        btn_today = Gtk.Button(label="Hoje")
        btn_today.add_css_class("cal-today-btn")
        btn_today.set_valign(Gtk.Align.CENTER)
        header.append(btn_today)

        btn_close = Gtk.Button(label="×")
        btn_close.add_css_class("cal-close-btn")
        btn_close.set_valign(Gtk.Align.CENTER)
        btn_close.connect("clicked", lambda _b: self.quit())
        header.append(btn_close)

        root.append(header)

        sep = Gtk.Separator(orientation=Gtk.Orientation.HORIZONTAL)
        sep.add_css_class("cal-sep")
        root.append(sep)

        cal = Gtk.Calendar()
        cal.set_show_heading(True)
        cal.set_show_day_names(True)
        cal.set_date(now)
        root.append(cal)

        btn_today.connect("clicked", lambda _b: cal.set_date(GLib.DateTime.new_now_local()))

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
        GLibUnix.signal_add(GLib.PRIORITY_DEFAULT, signal.SIGTERM, lambda: (self.quit(), GLib.SOURCE_REMOVE)[1])

        win.present()


if __name__ == "__main__":
    app = CalendarApp()
    app.run(None)
