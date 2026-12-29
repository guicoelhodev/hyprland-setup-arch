#!/usr/bin/env python3
"""
Tokyo Night System Monitor Widget for Hyprland (GTK4 + gtk4-layer-shell)
Anchored at bottom-right: shows CPU, RAM, and CPU Temp; expands on hover
to show detailed system information.
"""

from ctypes import CDLL
import atexit
import glob
import os
import platform
import shutil
import signal
import subprocess
import sys
import threading
import time

PID_FILE = "/tmp/hypr-syswidget.pid"


def handle_existing_instance(toggle: bool) -> bool:
    """Stop any running instance. If toggle=True and one was running, return True to exit."""
    if not os.path.exists(PID_FILE):
        return False
    try:
        with open(PID_FILE, "r", encoding="utf-8") as f:
            pid = int(f.read().strip())
        if pid != os.getpid():
            os.kill(pid, signal.SIGTERM)
            # Wait briefly for old instance to exit
            for _ in range(15):
                try:
                    os.kill(pid, 0)
                    time.sleep(0.05)
                except ProcessLookupError:
                    break
            try:
                os.remove(PID_FILE)
            except OSError:
                pass
            return toggle
    except (ValueError, ProcessLookupError, PermissionError):
        try:
            os.remove(PID_FILE)
        except OSError:
            pass
    return False


if __name__ == "__main__":
    if handle_existing_instance(toggle="--toggle" in sys.argv):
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
# Crisp Lucide-style SVG Icons
# ---------------------------------------------------------------------------
SVG_ICONS = {
    "cpu": (
        '<svg xmlns="http://www.w3.org/2000/svg" width="32" height="32" viewBox="0 0 24 24" '
        'fill="none" stroke="{color}" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">'
        '<rect x="5" y="5" width="14" height="14" rx="2"/>'
        '<rect x="9" y="9" width="6" height="6" rx="1" fill="{color}" fill-opacity="0.28"/>'
        '<path d="M9 2v3M15 2v3M9 19v3M15 19v3M2 9h3M2 15h3M19 9h3M19 15h3"/>'
        '</svg>'
    ),
    "ram": (
        '<svg xmlns="http://www.w3.org/2000/svg" width="32" height="32" viewBox="0 0 24 24" '
        'fill="none" stroke="{color}" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">'
        '<rect x="2" y="6" width="20" height="10" rx="2" fill="{color}" fill-opacity="0.14"/>'
        '<path d="M6 16v3M10 16v3M14 16v3M18 16v3"/>'
        '<rect x="5.5" y="9" width="2.5" height="4" rx="0.5" fill="{color}" stroke="none"/>'
        '<rect x="10.75" y="9" width="2.5" height="4" rx="0.5" fill="{color}" stroke="none"/>'
        '<rect x="16" y="9" width="2.5" height="4" rx="0.5" fill="{color}" stroke="none"/>'
        '</svg>'
    ),
    "temp": (
        '<svg xmlns="http://www.w3.org/2000/svg" width="32" height="32" viewBox="0 0 24 24" '
        'fill="none" stroke="{color}" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">'
        '<path d="M14 14.76V3.5a2.5 2.5 0 0 0-5 0v11.26a4.5 4.5 0 1 0 5 0z"/>'
        '<circle cx="11.5" cy="17.5" r="2" fill="{color}" stroke="none"/>'
        '<path d="M11.5 11v5"/>'
        '</svg>'
    ),
}

_TEXTURE_CACHE: dict[tuple[str, str], Gdk.Texture] = {}


def make_svg_texture(icon_name: str, color: str) -> Gdk.Texture:
    key = (icon_name, color)
    if key not in _TEXTURE_CACHE:
        svg_bytes = SVG_ICONS[icon_name].format(color=color).encode("utf-8")
        loader = GdkPixbuf.PixbufLoader.new_with_type("svg")
        loader.write(svg_bytes)
        loader.close()
        _TEXTURE_CACHE[key] = Gdk.Texture.new_for_pixbuf(loader.get_pixbuf())
    return _TEXTURE_CACHE[key]


def make_icon(icon_name: str, color: str, size: int = 15) -> Gtk.Image:
    img = Gtk.Image.new_from_paintable(make_svg_texture(icon_name, color))
    img.set_pixel_size(size)
    img.set_valign(Gtk.Align.CENTER)
    return img

# ---------------------------------------------------------------------------
# Tokyo Night Palette & CSS
# ---------------------------------------------------------------------------
CSS = b"""
window {
    background-color: transparent;
    color: #c0caf5;
    font-family: "FiraCode Nerd Font", "JetBrainsMono Nerd Font", monospace;
    font-size: 12px;
}

.widget-card {
    background-color: rgba(26, 27, 38, 0.94);
    border: 1px solid #414868;
    border-right: none;
    border-bottom: none;
    border-radius: 10px 0 0 0;
    transition: border-color 180ms ease;
}

.widget-card.hovered {
    border-color: #7aa2f7;
}

/* Compact always-visible bar */
.compact-bar {
    padding: 5px 6px;
}

.metric-chip {
    background-color: rgba(36, 40, 59, 0.78);
    border-radius: 6px;
    padding: 3px 8px;
}

.metric-val {
    font-size: 12px;
    font-weight: 700;
    color: #c0caf5;
}

.val-warn { color: #e0af68; }
.val-hot { color: #f7768e; }

/* Expanded details panel */
.details-box {
    padding: 12px 14px 8px 14px;
    min-width: 285px;
}

.details-header {
    margin-bottom: 6px;
}

.host-label {
    color: #7aa2f7;
    font-weight: 700;
    font-size: 12px;
}

.uptime-label {
    color: #565f89;
    font-size: 11px;
}

.kernel-label {
    color: #565f89;
    font-size: 10px;
    margin-bottom: 6px;
}

.section-sep {
    background-color: #292e42;
    min-height: 1px;
    margin: 7px 0px;
}

.bottom-sep {
    background-color: #292e42;
    min-height: 1px;
    margin: 6px 0px 0px 0px;
}

.row-title {
    color: #a9b1d6;
    font-size: 11px;
    font-weight: 600;
}

.row-value {
    color: #c0caf5;
    font-size: 11px;
    font-weight: 600;
}

.row-sub {
    color: #565f89;
    font-size: 10px;
}

.accent-blue { color: #7aa2f7; }
.accent-purple { color: #bb9af7; }
.accent-cyan { color: #7dcfff; }
.accent-green { color: #9ece6a; }
.accent-yellow { color: #e0af68; }
.accent-orange { color: #ff9e64; }
.accent-red { color: #f7768e; }
.accent-teal { color: #2ac3de; }

/* Progress bars */
progressbar {
    margin-top: 3px;
    margin-bottom: 4px;
}

progressbar > trough {
    background-color: #24283b;
    border-radius: 4px;
    min-height: 5px;
}

progressbar > trough > progress {
    border-radius: 4px;
    min-height: 5px;
    background-color: #7aa2f7;
}

progressbar.bar-cpu > trough > progress { background-color: #7aa2f7; }
progressbar.bar-ram > trough > progress { background-color: #bb9af7; }
progressbar.bar-disk > trough > progress { background-color: #2ac3de; }
progressbar.bar-warn > trough > progress { background-color: #e0af68; }
progressbar.bar-hot > trough > progress { background-color: #f7768e; }

.info-pill {
    background-color: #24283b;
    border-radius: 6px;
    padding: 5px 8px;
}
"""


# ---------------------------------------------------------------------------
# System Metrics Reader (Zero external Python dependencies)
# ---------------------------------------------------------------------------
class SystemMetrics:
    def __init__(self):
        self._prev_cpu = None
        self._prev_net = None
        self._prev_net_time = None
        self.hostname = platform.node()
        self.kernel = platform.release()
        self.cpu_cores = os.cpu_count() or 1
        self.has_nvidia = shutil.which("nvidia-smi") is not None
        self._gpu_lock = threading.Lock()
        self._gpu_cache = None
        self._gpu_last_fetch = 0.0
        self._gpu_fetching = False
        self._hwmon_paths = self._discover_hwmon()

    def _discover_hwmon(self) -> dict:
        paths = {"cpu_temp": None, "nvme_temp": None, "fan": None}
        for hw in sorted(glob.glob("/sys/class/hwmon/hwmon*")):
            try:
                with open(os.path.join(hw, "name"), "r", encoding="utf-8") as f:
                    name = f.read().strip()
            except OSError:
                continue
            if name in ("coretemp", "k10temp", "zenpower") and paths["cpu_temp"] is None:
                p = os.path.join(hw, "temp1_input")
                if os.path.exists(p):
                    paths["cpu_temp"] = p
            elif name == "nvme" and paths["nvme_temp"] is None:
                p = os.path.join(hw, "temp1_input")
                if os.path.exists(p):
                    paths["nvme_temp"] = p
            if paths["fan"] is None:
                fan_p = os.path.join(hw, "fan1_input")
                if os.path.exists(fan_p):
                    paths["fan"] = fan_p

        if paths["cpu_temp"] is None:
            for tz in sorted(glob.glob("/sys/class/thermal/thermal_zone*")):
                try:
                    with open(os.path.join(tz, "type"), "r", encoding="utf-8") as f:
                        t = f.read().strip()
                    if t in ("x86_pkg_temp", "TCPU", "acpitz"):
                        paths["cpu_temp"] = os.path.join(tz, "temp")
                        if t == "x86_pkg_temp":
                            break
                except OSError:
                    continue
        return paths

    def _read_int(self, path: str):
        if not path:
            return None
        try:
            with open(path, "r", encoding="utf-8") as f:
                return int(f.read().strip())
        except (OSError, ValueError):
            return None

    def read_cpu_percent(self) -> float:
        try:
            with open("/proc/stat", "r", encoding="utf-8") as f:
                parts = f.readline().split()
            vals = [int(x) for x in parts[1:9]]
            idle = vals[3] + vals[4]
            total = sum(vals)
            if self._prev_cpu is None:
                self._prev_cpu = (idle, total)
                return 0.0
            prev_idle, prev_total = self._prev_cpu
            self._prev_cpu = (idle, total)
            d_total = total - prev_total
            d_idle = idle - prev_idle
            if d_total <= 0:
                return 0.0
            return max(0.0, min(100.0, (1.0 - d_idle / d_total) * 100.0))
        except OSError:
            return 0.0

    def read_cpu_freq_ghz(self):
        freqs = []
        for p in glob.glob("/sys/devices/system/cpu/cpu[0-9]*/cpufreq/scaling_cur_freq"):
            v = self._read_int(p)
            if v is not None:
                freqs.append(v)
        if not freqs:
            return None
        return (sum(freqs) / len(freqs)) / 1_000_000.0

    def read_mem(self) -> dict:
        info = {}
        try:
            with open("/proc/meminfo", "r", encoding="utf-8") as f:
                for line in f:
                    k, v = line.split(":", 1)
                    info[k] = int(v.strip().split()[0])  # KiB
        except (OSError, ValueError):
            pass
        mem_total = info.get("MemTotal", 1)
        mem_avail = info.get("MemAvailable", info.get("MemFree", 0))
        mem_used = max(0, mem_total - mem_avail)
        swap_total = info.get("SwapTotal", 0)
        swap_free = info.get("SwapFree", 0)
        swap_used = max(0, swap_total - swap_free)
        return {
            "pct": (mem_used / mem_total) * 100.0 if mem_total else 0.0,
            "used_gib": mem_used / (1024 * 1024),
            "total_gib": mem_total / (1024 * 1024),
            "swap_used_gib": swap_used / (1024 * 1024),
            "swap_total_gib": swap_total / (1024 * 1024),
        }

    def read_cpu_temp(self):
        v = self._read_int(self._hwmon_paths["cpu_temp"])
        return v / 1000.0 if v is not None else None

    def read_nvme_temp(self):
        v = self._read_int(self._hwmon_paths["nvme_temp"])
        return v / 1000.0 if v is not None else None

    def read_fan_rpm(self):
        return self._read_int(self._hwmon_paths["fan"])

    def read_loadavg(self) -> str:
        try:
            with open("/proc/loadavg", "r", encoding="utf-8") as f:
                parts = f.read().split()
            return f"{parts[0]}  {parts[1]}  {parts[2]}"
        except OSError:
            return "--"

    def read_uptime(self) -> str:
        try:
            with open("/proc/uptime", "r", encoding="utf-8") as f:
                secs = int(float(f.read().split()[0]))
            days, rem = divmod(secs, 86400)
            hours, rem = divmod(rem, 3600)
            mins, _ = divmod(rem, 60)
            if days > 0:
                return f"up {days}d {hours}h {mins}m"
            if hours > 0:
                return f"up {hours}h {mins}m"
            return f"up {mins}m"
        except OSError:
            return "up --"

    def read_disk_root(self) -> dict:
        try:
            st = os.statvfs("/")
            total = st.f_blocks * st.f_frsize
            avail = st.f_bavail * st.f_frsize
            used = total - (st.f_bfree * st.f_frsize)
            pct = (used / (used + avail)) * 100.0 if (used + avail) > 0 else 0.0
            return {
                "pct": pct,
                "used_gib": used / (1024 ** 3),
                "total_gib": total / (1024 ** 3),
            }
        except OSError:
            return {"pct": 0.0, "used_gib": 0.0, "total_gib": 0.0}

    def read_net_speed(self) -> tuple[float, float]:
        """Returns (rx_bytes_per_sec, tx_bytes_per_sec)."""
        now = time.monotonic()
        rx_total = 0
        tx_total = 0
        try:
            with open("/proc/net/dev", "r", encoding="utf-8") as f:
                lines = f.readlines()[2:]
            for line in lines:
                if ":" not in line:
                    continue
                iface, data = line.split(":", 1)
                iface = iface.strip()
                if iface == "lo" or iface.startswith("docker") or iface.startswith("veth"):
                    continue
                cols = data.split()
                rx_total += int(cols[0])
                tx_total += int(cols[8])
        except (OSError, ValueError, IndexError):
            return (0.0, 0.0)

        if self._prev_net is None or self._prev_net_time is None:
            self._prev_net = (rx_total, tx_total)
            self._prev_net_time = now
            return (0.0, 0.0)

        dt = max(0.1, now - self._prev_net_time)
        rx_rate = max(0.0, (rx_total - self._prev_net[0]) / dt)
        tx_rate = max(0.0, (tx_total - self._prev_net[1]) / dt)
        self._prev_net = (rx_total, tx_total)
        self._prev_net_time = now
        return (rx_rate, tx_rate)

    def read_battery(self):
        for bat in sorted(glob.glob("/sys/class/power_supply/BAT*")):
            cap = self._read_int(os.path.join(bat, "capacity"))
            if cap is None:
                continue
            status = ""
            try:
                with open(os.path.join(bat, "status"), "r", encoding="utf-8") as f:
                    status = f.read().strip()
            except OSError:
                pass
            return (cap, status)
        return None

    def request_gpu_async(self):
        """Fetch NVIDIA GPU info in background (throttled to every 4s, only called on hover)."""
        if not self.has_nvidia:
            return
        now = time.monotonic()
        with self._gpu_lock:
            if self._gpu_fetching or (now - self._gpu_last_fetch) < 4.0:
                return
            self._gpu_fetching = True

        def worker():
            result = None
            try:
                out = subprocess.check_output(
                    [
                        "nvidia-smi",
                        "--query-gpu=name,temperature.gpu,utilization.gpu,memory.used,memory.total",
                        "--format=csv,noheader,nounits",
                    ],
                    stderr=subprocess.DEVNULL,
                    timeout=2.0,
                    text=True,
                ).strip()
                if out:
                    parts = [p.strip() for p in out.splitlines()[0].split(",")]
                    if len(parts) >= 5:
                        name = parts[0].replace("NVIDIA GeForce ", "").replace("NVIDIA ", "")
                        result = {
                            "name": name,
                            "temp": float(parts[1]),
                            "util": int(float(parts[2])),
                            "mem_used": int(float(parts[3])),
                            "mem_total": int(float(parts[4])),
                        }
            except Exception:
                result = None
            with self._gpu_lock:
                self._gpu_cache = result
                self._gpu_last_fetch = time.monotonic()
                self._gpu_fetching = False

        threading.Thread(target=worker, daemon=True).start()

    def get_gpu_cached(self):
        with self._gpu_lock:
            return self._gpu_cache


def fmt_speed(bps: float) -> str:
    if bps >= 1024 * 1024:
        return f"{bps / (1024 * 1024):.1f} MB/s"
    if bps >= 1024:
        return f"{bps / 1024:.0f} KB/s"
    return f"{bps:.0f} B/s"


# ---------------------------------------------------------------------------
# GTK4 Layer-Shell Application
# ---------------------------------------------------------------------------
class SysWidgetApp(Gtk.Application):
    def __init__(self):
        super().__init__(application_id="dev.guicoelho.HyprSysWidget")
        self.win = None
        self.metrics = SystemMetrics()
        self.hovered = False
        self._leave_timeout_id = None

    def _set_bar_level(self, bar: Gtk.ProgressBar, pct: float, base_class: str):
        bar.set_fraction(max(0.0, min(1.0, pct / 100.0)))
        for cls in ("bar-warn", "bar-hot"):
            bar.remove_css_class(cls)
        if pct >= 85.0:
            bar.add_css_class("bar-hot")
        elif pct >= 70.0:
            bar.add_css_class("bar-warn")
        else:
            bar.add_css_class(base_class)

    def _set_val_class(self, label: Gtk.Label, val: float, warn: float, hot: float):
        label.remove_css_class("val-warn")
        label.remove_css_class("val-hot")
        if val >= hot:
            label.add_css_class("val-hot")
        elif val >= warn:
            label.add_css_class("val-warn")

    def _set_temp_icon_color(self, img: Gtk.Image, temp: float):
        if temp >= 80.0:
            color = "#f7768e"
        elif temp >= 65.0:
            color = "#e0af68"
        else:
            color = "#9ece6a"
        img.set_from_paintable(make_svg_texture("temp", color))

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
        win.set_title("System Monitor")
        win.set_resizable(False)
        win.set_decorated(False)
        self.win = win

        # Wayland Layer Shell: bottom-right corner, non-intrusive
        Gtk4LayerShell.init_for_window(win)
        Gtk4LayerShell.set_layer(win, Gtk4LayerShell.Layer.TOP)
        Gtk4LayerShell.set_namespace(win, "hypr-syswidget")
        Gtk4LayerShell.set_anchor(win, Gtk4LayerShell.Edge.BOTTOM, True)
        Gtk4LayerShell.set_anchor(win, Gtk4LayerShell.Edge.RIGHT, True)
        Gtk4LayerShell.set_margin(win, Gtk4LayerShell.Edge.BOTTOM, 0)
        Gtk4LayerShell.set_margin(win, Gtk4LayerShell.Edge.RIGHT, 0)
        Gtk4LayerShell.set_exclusive_zone(win, 0)
        Gtk4LayerShell.set_keyboard_mode(win, Gtk4LayerShell.KeyboardMode.NONE)

        self.card = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=0)
        self.card.add_css_class("widget-card")
        win.set_child(self.card)

        # ---- Hover-expanded details (slides up above the compact bar) ----
        self.revealer = Gtk.Revealer()
        self.revealer.set_transition_type(Gtk.RevealerTransitionType.SLIDE_UP)
        self.revealer.set_transition_duration(180)
        self.revealer.set_reveal_child(False)
        self.card.append(self.revealer)

        self.details_wrapper = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=0)
        self.details_wrapper.set_visible(False)
        details = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=2)
        details.add_css_class("details-box")
        self.details_wrapper.append(details)

        # Header: Host + Uptime
        hdr = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=8)
        hdr.add_css_class("details-header")
        lbl_host = Gtk.Label(label=f"󰣇  {self.metrics.hostname}", xalign=0)
        lbl_host.add_css_class("host-label")
        lbl_host.set_hexpand(True)
        self.lbl_uptime = Gtk.Label(label="up --", xalign=1)
        self.lbl_uptime.add_css_class("uptime-label")
        hdr.append(lbl_host)
        hdr.append(self.lbl_uptime)
        details.append(hdr)

        lbl_kernel = Gtk.Label(label=f"Kernel {self.metrics.kernel}", xalign=0)
        lbl_kernel.add_css_class("kernel-label")
        details.append(lbl_kernel)

        sep1 = Gtk.Separator(orientation=Gtk.Orientation.HORIZONTAL)
        sep1.add_css_class("section-sep")
        details.append(sep1)

        # CPU detailed row
        cpu_row = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=6)
        lbl_cpu_t = Gtk.Label(label="  CPU", xalign=0)
        lbl_cpu_t.add_css_class("row-title")
        lbl_cpu_t.add_css_class("accent-blue")
        lbl_cpu_t.set_hexpand(True)
        self.lbl_cpu_detail = Gtk.Label(label="--%  •  -- GHz", xalign=1)
        self.lbl_cpu_detail.add_css_class("row-value")
        cpu_row.append(lbl_cpu_t)
        cpu_row.append(self.lbl_cpu_detail)
        details.append(cpu_row)

        self.bar_cpu = Gtk.ProgressBar()
        self.bar_cpu.add_css_class("bar-cpu")
        details.append(self.bar_cpu)

        self.lbl_load = Gtk.Label(label="Load: --", xalign=0)
        self.lbl_load.add_css_class("row-sub")
        details.append(self.lbl_load)

        # RAM detailed row
        ram_row = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=6)
        ram_row.set_margin_top(6)
        lbl_ram_t = Gtk.Label(label="  RAM", xalign=0)
        lbl_ram_t.add_css_class("row-title")
        lbl_ram_t.add_css_class("accent-purple")
        lbl_ram_t.set_hexpand(True)
        self.lbl_ram_detail = Gtk.Label(label="-- / -- GiB", xalign=1)
        self.lbl_ram_detail.add_css_class("row-value")
        ram_row.append(lbl_ram_t)
        ram_row.append(self.lbl_ram_detail)
        details.append(ram_row)

        self.bar_ram = Gtk.ProgressBar()
        self.bar_ram.add_css_class("bar-ram")
        details.append(self.bar_ram)

        self.lbl_swap = Gtk.Label(label="Swap: --", xalign=0)
        self.lbl_swap.add_css_class("row-sub")
        details.append(self.lbl_swap)

        # Disk detailed row
        disk_row = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=6)
        disk_row.set_margin_top(6)
        lbl_disk_t = Gtk.Label(label="󰋊  Disco (/)", xalign=0)
        lbl_disk_t.add_css_class("row-title")
        lbl_disk_t.add_css_class("accent-teal")
        lbl_disk_t.set_hexpand(True)
        self.lbl_disk_detail = Gtk.Label(label="-- / -- GiB", xalign=1)
        self.lbl_disk_detail.add_css_class("row-value")
        disk_row.append(lbl_disk_t)
        disk_row.append(self.lbl_disk_detail)
        details.append(disk_row)

        self.bar_disk = Gtk.ProgressBar()
        self.bar_disk.add_css_class("bar-disk")
        details.append(self.bar_disk)

        sep2 = Gtk.Separator(orientation=Gtk.Orientation.HORIZONTAL)
        sep2.add_css_class("section-sep")
        details.append(sep2)

        # Sensors & Hardware pill (Temp, NVMe, Fan, GPU)
        pill = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=4)
        pill.add_css_class("info-pill")

        # Temps / Fan row
        tf_row = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=8)
        self.lbl_nvme = Gtk.Label(label="󰔏 NVMe --°C", xalign=0)
        self.lbl_nvme.add_css_class("row-sub")
        self.lbl_nvme.set_hexpand(True)
        self.lbl_fan = Gtk.Label(label="󰈐 -- RPM", xalign=1)
        self.lbl_fan.add_css_class("row-sub")
        tf_row.append(self.lbl_nvme)
        tf_row.append(self.lbl_fan)
        pill.append(tf_row)

        # Network row
        net_row = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=8)
        self.lbl_net_rx = Gtk.Label(label="󰇚 0 B/s", xalign=0)
        self.lbl_net_rx.add_css_class("row-sub")
        self.lbl_net_rx.add_css_class("accent-cyan")
        self.lbl_net_rx.set_hexpand(True)
        self.lbl_net_tx = Gtk.Label(label="󰕒 0 B/s", xalign=1)
        self.lbl_net_tx.add_css_class("row-sub")
        self.lbl_net_tx.add_css_class("accent-orange")
        net_row.append(self.lbl_net_rx)
        net_row.append(self.lbl_net_tx)
        pill.append(net_row)

        # GPU row (shown if nvidia-smi is available)
        self.gpu_row = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=8)
        self.lbl_gpu_name = Gtk.Label(label="󰢮 GPU", xalign=0)
        self.lbl_gpu_name.add_css_class("row-sub")
        self.lbl_gpu_name.add_css_class("accent-green")
        self.lbl_gpu_name.set_hexpand(True)
        self.lbl_gpu_val = Gtk.Label(label="--", xalign=1)
        self.lbl_gpu_val.add_css_class("row-sub")
        self.gpu_row.append(self.lbl_gpu_name)
        self.gpu_row.append(self.lbl_gpu_val)
        self.gpu_row.set_visible(self.metrics.has_nvidia)
        pill.append(self.gpu_row)

        # Battery row (shown on laptops)
        self.bat_row = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=8)
        self.lbl_bat_left = Gtk.Label(label="󰁹 Bateria", xalign=0)
        self.lbl_bat_left.add_css_class("row-sub")
        self.lbl_bat_left.add_css_class("accent-yellow")
        self.lbl_bat_left.set_hexpand(True)
        self.lbl_bat_val = Gtk.Label(label="--%", xalign=1)
        self.lbl_bat_val.add_css_class("row-sub")
        self.bat_row.append(self.lbl_bat_left)
        self.bat_row.append(self.lbl_bat_val)
        pill.append(self.bat_row)

        details.append(pill)

        bottom_sep = Gtk.Separator(orientation=Gtk.Orientation.HORIZONTAL)
        bottom_sep.add_css_class("bottom-sep")
        self.details_wrapper.append(bottom_sep)

        self.revealer.set_child(self.details_wrapper)
        self.revealer.connect("notify::child-revealed", self._on_reveal_done)

        # ---- Compact always-visible bar (CPU | RAM | TEMP) ----
        compact = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=5)
        compact.add_css_class("compact-bar")
        compact.set_halign(Gtk.Align.END)

        # CPU chip
        cpu_chip = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=6)
        cpu_chip.add_css_class("metric-chip")
        cpu_chip.set_valign(Gtk.Align.CENTER)
        ic_cpu = make_icon("cpu", "#7aa2f7", 15)
        self.lbl_cpu = Gtk.Label(label="--%")
        self.lbl_cpu.add_css_class("metric-val")
        self.lbl_cpu.set_valign(Gtk.Align.CENTER)
        self.lbl_cpu.set_width_chars(3)
        self.lbl_cpu.set_xalign(1.0)
        cpu_chip.append(ic_cpu)
        cpu_chip.append(self.lbl_cpu)
        compact.append(cpu_chip)

        # RAM chip
        ram_chip = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=6)
        ram_chip.add_css_class("metric-chip")
        ram_chip.set_valign(Gtk.Align.CENTER)
        ic_ram = make_icon("ram", "#bb9af7", 15)
        self.lbl_ram = Gtk.Label(label="--%")
        self.lbl_ram.add_css_class("metric-val")
        self.lbl_ram.set_valign(Gtk.Align.CENTER)
        self.lbl_ram.set_width_chars(3)
        self.lbl_ram.set_xalign(1.0)
        ram_chip.append(ic_ram)
        ram_chip.append(self.lbl_ram)
        compact.append(ram_chip)

        # Temp chip
        temp_chip = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=5)
        temp_chip.add_css_class("metric-chip")
        temp_chip.set_valign(Gtk.Align.CENTER)
        self.ic_temp = make_icon("temp", "#9ece6a", 15)
        self.lbl_temp = Gtk.Label(label="--°C")
        self.lbl_temp.add_css_class("metric-val")
        self.lbl_temp.set_valign(Gtk.Align.CENTER)
        self.lbl_temp.set_width_chars(4)
        self.lbl_temp.set_xalign(1.0)
        temp_chip.append(self.ic_temp)
        temp_chip.append(self.lbl_temp)
        compact.append(temp_chip)

        self.card.append(compact)

        # ---- Hover controller ----
        motion = Gtk.EventControllerMotion()
        motion.connect("enter", self._on_enter)
        motion.connect("leave", self._on_leave)
        self.card.add_controller(motion)

        # Clean exit on SIGTERM / SIGINT
        GLibUnix.signal_add(GLib.PRIORITY_DEFAULT, signal.SIGTERM, lambda: (self.quit(), GLib.SOURCE_REMOVE)[1])
        GLibUnix.signal_add(GLib.PRIORITY_DEFAULT, signal.SIGINT, lambda: (self.quit(), GLib.SOURCE_REMOVE)[1])

        # Initial prime + periodic refresh (every 1.5s)
        self.metrics.read_cpu_percent()
        self.metrics.read_net_speed()
        self._update_metrics()
        GLib.timeout_add(1500, self._update_metrics)

        win.present()

    def _on_reveal_done(self, revealer, _pspec):
        if not revealer.get_child_revealed() and not self.hovered:
            self.details_wrapper.set_visible(False)
            self.win.set_default_size(-1, -1)

    def _on_enter(self, _ctrl, _x, _y):
        if self._leave_timeout_id is not None:
            GLib.source_remove(self._leave_timeout_id)
            self._leave_timeout_id = None
        if not self.hovered:
            self.hovered = True
            self.card.add_css_class("hovered")
            self.details_wrapper.set_visible(True)
            self.revealer.set_reveal_child(True)
            self.metrics.request_gpu_async()
            self._update_metrics()

    def _on_leave(self, _ctrl):
        if self._leave_timeout_id is not None:
            GLib.source_remove(self._leave_timeout_id)

        def do_collapse():
            self._leave_timeout_id = None
            self.hovered = False
            self.card.remove_css_class("hovered")
            self.revealer.set_reveal_child(False)
            return GLib.SOURCE_REMOVE

        self._leave_timeout_id = GLib.timeout_add(140, do_collapse)

    def _update_metrics(self):
        # Always update compact metrics (CPU, RAM, Temp)
        cpu = self.metrics.read_cpu_percent()
        mem = self.metrics.read_mem()
        temp = self.metrics.read_cpu_temp()

        self.lbl_cpu.set_label(f"{cpu:.0f}%")
        self._set_val_class(self.lbl_cpu, cpu, warn=70.0, hot=85.0)

        self.lbl_ram.set_label(f"{mem['pct']:.0f}%")
        self._set_val_class(self.lbl_ram, mem["pct"], warn=75.0, hot=90.0)

        if temp is not None:
            self.lbl_temp.set_label(f"{temp:.0f}°C")
            self._set_temp_icon_color(self.ic_temp, temp)
            self._set_val_class(self.lbl_temp, temp, warn=65.0, hot=80.0)
        else:
            self.lbl_temp.set_label("--°C")

        # Update detailed panel when hovered (keeps idle overhead minimal)
        if self.hovered:
            self.lbl_uptime.set_label(self.metrics.read_uptime())

            freq = self.metrics.read_cpu_freq_ghz()
            freq_str = f"{freq:.2f} GHz" if freq is not None else f"{self.metrics.cpu_cores} cores"
            self.lbl_cpu_detail.set_label(f"{cpu:.1f}%  •  {freq_str}")
            self._set_bar_level(self.bar_cpu, cpu, "bar-cpu")
            self.lbl_load.set_label(f"Load avg: {self.metrics.read_loadavg()}  ({self.metrics.cpu_cores} threads)")

            self.lbl_ram_detail.set_label(f"{mem['used_gib']:.1f} / {mem['total_gib']:.1f} GiB  ({mem['pct']:.0f}%)")
            self._set_bar_level(self.bar_ram, mem["pct"], "bar-ram")
            if mem["swap_total_gib"] > 0:
                self.lbl_swap.set_label(f"Swap: {mem['swap_used_gib']:.2f} / {mem['swap_total_gib']:.1f} GiB")
            else:
                self.lbl_swap.set_label("Swap: desativado")

            disk = self.metrics.read_disk_root()
            self.lbl_disk_detail.set_label(f"{disk['used_gib']:.0f} / {disk['total_gib']:.0f} GiB  ({disk['pct']:.0f}%)")
            self._set_bar_level(self.bar_disk, disk["pct"], "bar-disk")

            nvme = self.metrics.read_nvme_temp()
            self.lbl_nvme.set_label(f"󰔏 NVMe {nvme:.0f}°C" if nvme is not None else "󰔏 NVMe --")

            fan = self.metrics.read_fan_rpm()
            self.lbl_fan.set_label(f"󰈐 {fan} RPM" if fan is not None else "󰈐 -- RPM")

            rx, tx = self.metrics.read_net_speed()
            self.lbl_net_rx.set_label(f"󰇚 {fmt_speed(rx)}")
            self.lbl_net_tx.set_label(f"󰕒 {fmt_speed(tx)}")

            if self.metrics.has_nvidia:
                self.metrics.request_gpu_async()
                gpu = self.metrics.get_gpu_cached()
                if gpu:
                    self.lbl_gpu_name.set_label(f"󰢮 {gpu['name']}")
                    self.lbl_gpu_val.set_label(f"{gpu['util']}% • {gpu['temp']:.0f}°C • {gpu['mem_used']}M")
                else:
                    self.lbl_gpu_val.set_label("lendo...")

            bat = self.metrics.read_battery()
            if bat is not None:
                cap, status = bat
                status_pt = {
                    "Charging": "Carregando",
                    "Discharging": "Bateria",
                    "Full": "Completa",
                    "Not charging": "Conectado",
                }.get(status, status)
                self.bat_row.set_visible(True)
                self.lbl_bat_val.set_label(f"{cap}% ({status_pt})")
            else:
                self.bat_row.set_visible(False)

        return GLib.SOURCE_CONTINUE


if __name__ == "__main__":
    app = SysWidgetApp()
    app.run(None)
