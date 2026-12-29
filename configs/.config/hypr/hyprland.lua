-- -----------------------------------------------------
-- Hyprland Native Configuration (Lua)
-- Minimalist, flat, zero-gap setup — no third-party framework
-- -----------------------------------------------------

local mainMod = "SUPER"

-- -----------------------------------------------------
-- Monitors
-- -----------------------------------------------------
hl.monitor({
    output = "",
    mode = "preferred",
    position = "auto",
    scale = 1,
})

-- -----------------------------------------------------
-- Environment Variables
-- -----------------------------------------------------
hl.env("DESKTOP_SESSION", "Hyprland")
hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_TYPE", "wayland")
hl.env("XDG_SESSION_DESKTOP", "Hyprland")

-- Toolkit backends
hl.env("OZONE_PLATFORM", "wayland")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "wayland")
hl.env("GDK_BACKEND", "wayland,x11,*")
hl.env("GDK_SCALE", "1")
hl.env("CLUTTER_BACKEND", "wayland")
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")
hl.env("SDL_VIDEODRIVER", "wayland")
hl.env("MOZ_ENABLE_WAYLAND", "1")

-- NVIDIA
hl.env("LIBVA_DRIVER_NAME", "nvidia")
hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")

-- Cursor
hl.env("XCURSOR_THEME", "Bibata-Modern-Ice")
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")

-- -----------------------------------------------------
-- General / Decoration / Animations / Input / Misc
-- -----------------------------------------------------
hl.config({
    general = {
        border_size = 1,
        gaps_in = 0,
        gaps_out = 0,
        col = {
            active_border = "rgba(2a2f3aff)",
            inactive_border = "rgba(1b1f27ff)",
        },
        resize_on_border = true,
        allow_tearing = false,
        layout = "dwindle",
    },

    decoration = {
        rounding = 0,
        active_opacity = 1.0,
        inactive_opacity = 1.0,
        fullscreen_opacity = 1.0,
        dim_inactive = false,
        dim_strength = 0.0,
        shadow = {
            enabled = false,
        },
        blur = {
            enabled = false,
        },
    },

    animations = {
        enabled = false,
    },

    dwindle = {
        preserve_split = true,
    },

    input = {
        kb_layout = "us",
        kb_variant = "intl",
        repeat_delay = 300,
        repeat_rate = 50,
        follow_mouse = 1,
        sensitivity = 0,
        touchpad = {
            natural_scroll = true,
        },
    },

    binds = {
        workspace_back_and_forth = false,
        allow_workspace_cycles = true,
        pass_mouse_when_bound = false,
    },

    misc = {
        disable_hyprland_logo = true,
        disable_splash_rendering = true,
        force_default_wallpaper = 0,
        initial_workspace_tracking = 1,
        on_focus_under_fullscreen = 1,
        allow_session_lock_restore = true,
    },

    xwayland = {
        force_zero_scaling = true,
    },
})

-- -----------------------------------------------------
-- Autostart
-- -----------------------------------------------------
hl.on("hyprland.start", function()
    hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")
    hl.exec_cmd("systemctl --user restart xdg-desktop-portal-hyprland xdg-desktop-portal")
    hl.exec_cmd("hyprctl setcursor Bibata-Modern-Ice 24")
    hl.exec_cmd("hyprpaper")
    hl.exec_cmd("hypridle")
    hl.exec_cmd("hyprsunset")
    hl.exec_cmd("waybar")
    hl.exec_cmd("~/.config/hypr/scripts/syswidget.py")
    hl.exec_cmd("swaync")
    hl.exec_cmd("/usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1")
    hl.exec_cmd("blueman-applet")
    hl.exec_cmd("wl-paste --watch cliphist store")
end)

-- -----------------------------------------------------
-- Window Rules
-- -----------------------------------------------------
hl.window_rule({
    name = "gnome-calculator",
    match = { class = "org.gnome.Calculator" },
    float = true,
    center = true,
    size = "700 600",
})

hl.window_rule({
    name = "pavucontrol",
    match = { class = "org.pulseaudio.pavucontrol" },
    float = true,
    center = true,
    size = "800 600",
})

hl.window_rule({
    name = "blueman-manager",
    match = { class = "blueman-manager" },
    float = true,
    center = true,
    size = "700 500",
})

hl.window_rule({
    name = "nm-connection-editor",
    match = { class = "nm-connection-editor" },
    float = true,
    center = true,
    size = "800 700",
})

hl.window_rule({
    name = "xdg-desktop-portal-gtk",
    match = { class = "xdg-desktop-portal-gtk" },
    float = true,
    size = "800 600",
})

hl.window_rule({
    name = "hyprland-share-picker",
    match = { class = "hyprland-share-picker" },
    float = true,
    pin = true,
    center = true,
    size = "600 400",
})

hl.window_rule({
    name = "picture-in-picture",
    match = { title = [[^([Pp]icture[-\s]?[Ii]n[-\s]?[Pp]icture)(.*)$]] },
    float = true,
    pin = true,
    focus_on_activate = false,
    no_initial_focus = true,
    suppress_event = "activate",
})

-- -----------------------------------------------------
-- Keybindings
-- -----------------------------------------------------
-- Core apps & bar
hl.bind(mainMod .. " + RETURN", hl.dsp.exec_cmd("kitty"), { description = "Open terminal" })
hl.bind(mainMod .. " + D", hl.dsp.exec_cmd("rofi -show drun"), { description = "Open application launcher" })
hl.bind(mainMod .. " + B", hl.dsp.exec_cmd("pkill -SIGUSR1 waybar || waybar &"), { description = "Toggle waybar" })
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd("kitty -e yazi"), { description = "Open file manager" })
hl.bind(mainMod .. " + V", hl.dsp.exec_cmd("cliphist list | rofi -dmenu -p clipboard | cliphist decode | wl-copy"), { description = "Clipboard history" })
hl.bind(mainMod .. " + W", hl.dsp.exec_cmd("~/.config/hypr/scripts/wallpaper.sh"), { description = "Wallpaper picker" })

-- Screenshot & night light
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.exec_cmd("grimblast --notify copy area"), { description = "Capture selection" })
hl.bind(mainMod .. " + N", hl.dsp.exec_cmd("pgrep -x hyprsunset >/dev/null && pkill -x hyprsunset || hyprsunset &"), { description = "Toggle night light" })

-- Session
hl.bind(mainMod .. " + SHIFT + ESCAPE", hl.dsp.exec_cmd("hyprlock --immediate-render --no-fade-in"), { description = "Lock screen" })
hl.bind(mainMod .. " + SHIFT + E", hl.dsp.exec_cmd("~/.config/hypr/scripts/powermenu.sh"), { description = "Power menu" })

-- Window management
hl.bind(mainMod .. " + Q", hl.dsp.window.close(), { description = "Close active window" })
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }), { description = "Toggle fullscreen" })
hl.bind(mainMod .. " + M", hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" }), { description = "Toggle maximize" })
hl.bind(mainMod .. " + T", hl.dsp.window.float({ action = "toggle" }), { description = "Toggle floating" })
hl.bind(mainMod .. " + SHIFT + I", hl.dsp.layout("togglesplit"), { description = "Toggle split direction" })

-- Mouse move / resize
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true, description = "Move window" })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true, description = "Resize window" })

-- Vim navigation (focus / swap / resize)
local directions = {
    H = { direction = "left",  swap = "l", resize_x = -100, resize_y = 0 },
    J = { direction = "down",  swap = "d", resize_x = 0,    resize_y = 100 },
    K = { direction = "up",    swap = "u", resize_x = 0,    resize_y = -100 },
    L = { direction = "right", swap = "r", resize_x = 100,  resize_y = 0 },
}

for key, d in pairs(directions) do
    hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ direction = d.direction }), { description = "Focus " .. d.direction })
    hl.bind(mainMod .. " + CTRL + " .. key, hl.dsp.window.swap({ direction = d.swap }), { description = "Swap " .. d.direction })
    hl.bind(mainMod .. " + ALT + " .. key, hl.dsp.window.swap({ direction = d.swap }), { description = "Swap " .. d.direction })
    hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.resize({ x = d.resize_x, y = d.resize_y, relative = true }), { repeating = true, description = "Resize " .. d.direction })
end

-- Workspaces (1..10 mapped to keys 1..9, 0)
for i = 1, 10 do
    local key = i % 10
    hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ workspace = i }), { description = "Workspace " .. i })
    hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }), { description = "Move window to workspace " .. i })
end

-- Hardware keys (volume, brightness, media)
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true, description = "Volume up" })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), { locked = true, repeating = true, description = "Volume down" })
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), { locked = true, description = "Mute toggle" })
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), { locked = true, description = "Mic mute toggle" })
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"), { locked = true, repeating = true, description = "Brightness up" })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"), { locked = true, repeating = true, description = "Brightness down" })
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true, description = "Next track" })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true, description = "Pause" })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true, description = "Play" })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true, description = "Previous track" })
