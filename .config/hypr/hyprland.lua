local ok, colors = pcall(dofile, os.getenv("HOME") .. "/.config/hypr/colors.lua"); if not ok then colors = { primary = "rgba(886e75ee)", secondary = "rgba(b58900ee)", inactive = "rgba(93a1a188)" } end
------------------
---- MONITORS ----
------------------

hl.monitor({
    output   = "eDP-1",
    mode     = "1920x1080@144",
    position = "0x0",
    scale    = 1,
})


---------------------
---- MY PROGRAMS ----
---------------------

local terminal    = "alacritty"
local fileManager = "thunar"
local menu        = "hyprlauncher"
local fileSearch  = "rofi -show drun"
local browser     = "brave --ozone-platform=wayland"


-------------------
---- AUTOSTART ----
-------------------

hl.on("hyprland.start", function()
    -- System applications
    hl.exec_cmd("xwaylandvideobridge")
    hl.exec_cmd("wl-paste -p --watch wl-copy -pc")
    hl.exec_cmd("systemctl --user start hyprpolkitagent")
    hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP=Hyprland")
    hl.exec_cmd("gnome-keyring-daemon --start --components=secret")

    -- Desktop experience applications
    hl.exec_cmd("swaync -c ~/.config/swaync/config.json -s ~/.config/swaync/style.css")
    hl.exec_cmd("swww-daemon")
    hl.exec_cmd("hypridle")
    hl.exec_cmd("waybar")
end)


-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------

hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("cursor", "Colloid-cursors")

hl.env("XDG_SESSION_TYPE", "wayland")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")

-- NVIDIA GPU Configurations
hl.env("LIBVA_DRIVER_NAME", "nvidia")
hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")
hl.env("GBM_BACKEND", "nvidia-drm")
hl.env("render", "nvidia")
hl.env("NVD_BACKEND", "direct")

-- OpenGL optimizations
hl.env("__GL_THREADED_OPTIMIZATIONS", "1")

-- GTK and Application Theme Settings
-- hl.env("GTK_THEME", "Kripton")
-- hl.env("GTK_ICON_THEME", "kora-grey")
hl.env("GDK_BACKEND", "wayland")

-- Qt platform settings
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("QT_AUTO_SCREEN_SCALE_FACTOR", "1")
hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")

hl.env("WLR_RENDERER_ALLOW_SOFTWARE", "0")
hl.env("HYPRLAND_DISABLE_ANIMATIONS", "false")


-----------------------
---- LOOK AND FEEL ----
-----------------------

hl.config({
    general = {
        gaps_in  = 3,
        gaps_out = 5,

        border_size = 1,

        col = {
            active_border   = { colors = { colors.primary, colors.secondary }, angle = 45 },
            inactive_border = colors.inactive,
        },

        resize_on_border = true,
        allow_tearing    = false,
        layout           = "master",
    },

    decoration = {
        rounding       = 12,
        rounding_power = 4,

        active_opacity   = 0.96,
        inactive_opacity = 0.88,
        dim_inactive     = true,
        dim_strength     = 0.08,

        shadow = {
            enabled      = true,
            range        = 12,
            render_power = 3,
            color        = 0x66000000,
        },

        blur = {
            enabled           = true,
            size              = 7,
            passes            = 3,
            new_optimizations = true,
            ignore_opacity    = true,
            xray              = false,
            noise             = 0.015,
            contrast          = 0.95,
            brightness        = 0.90,
            vibrancy          = 0.22,
        },
    },

    animations = {
        enabled = true,
    },

    dwindle = {
        preserve_split = true,
    },

    master = {
        allow_small_split    = true,
        mfact                = 0.55,
        new_status           = "slave",
        new_on_top           = false,
        new_on_active        = "none",
        orientation          = "left",
        smart_resizing       = true,
        drop_at_cursor       = true,
    },

    misc = {
        force_default_wallpaper = -1,
        disable_hyprland_logo   = true,
    },

    cursor = {
        no_hardware_cursors = true,
    },

    layers = {
        allow_new_top_layers_over_existing_fullscreen = true,
    },
})

-- Curves & Animations
hl.curve("easeOutQuint",   { type = "bezier", points = { { 0.23, 1 },    { 0.32, 1 }    } })
hl.curve("easeInOutCubic", { type = "bezier", points = { { 0.65, 0.05 }, { 0.36, 1 }    } })
hl.curve("linear",         { type = "bezier", points = { { 0, 0 },       { 1, 1 }       } })
hl.curve("almostLinear",   { type = "bezier", points = { { 0.5, 0.5 },   { 0.75, 1 }    } })
hl.curve("quick",          { type = "bezier", points = { { 0.15, 0 },    { 0.1, 1 }     } })

hl.animation({ leaf = "global",        enabled = true, speed = 10,   bezier = "default" })
hl.animation({ leaf = "border",        enabled = true, speed = 5.39, bezier = "easeOutQuint" })
hl.animation({ leaf = "windows",       enabled = true, speed = 4.79, bezier = "easeOutQuint" })
hl.curve("overshot", { type = "bezier", points = { { 0.05, 0.9 }, { 0.1, 1.05 } } })
hl.animation({ leaf = "windowsIn",     enabled = true, speed = 4.2,  bezier = "overshot",     style = "popin 86%" })
hl.animation({ leaf = "windowsOut",    enabled = true, speed = 2.6,  bezier = "easeOutQuint", style = "popin 88%" })
hl.animation({ leaf = "fadeIn",        enabled = true, speed = 1.73, bezier = "almostLinear" })
hl.animation({ leaf = "fadeOut",       enabled = true, speed = 1.46, bezier = "almostLinear" })
hl.animation({ leaf = "fade",          enabled = true, speed = 3.03, bezier = "quick" })
hl.animation({ leaf = "layers",        enabled = true, speed = 3.81, bezier = "easeOutQuint" })
hl.animation({ leaf = "layersIn",      enabled = true, speed = 4,    bezier = "easeOutQuint", style = "fade" })
hl.animation({ leaf = "layersOut",     enabled = true, speed = 1.5,  bezier = "linear",       style = "fade" })
hl.animation({ leaf = "fadeLayersIn",  enabled = true, speed = 1.79, bezier = "almostLinear" })
hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 1.39, bezier = "almostLinear" })
hl.animation({ leaf = "workspaces",    enabled = true, speed = 2.34, bezier = "almostLinear", style = "slide" })
hl.animation({ leaf = "workspacesIn",  enabled = true, speed = 2.34, bezier = "almostLinear", style = "slide" })
hl.animation({ leaf = "workspacesOut", enabled = true, speed = 2.34, bezier = "almostLinear", style = "slide" })
hl.animation({ leaf = "zoomFactor",    enabled = true, speed = 7,    bezier = "quick" })


---------------
---- INPUT ----
---------------

hl.config({
    input = {
        kb_layout  = "us",
        kb_variant = "",
        kb_model   = "",
        kb_options = "ctrl:nocaps",
        kb_rules   = "",

        follow_mouse = 1,
        sensitivity  = 0,

        touchpad = {
            natural_scroll = true,
        },
    },
})

hl.gesture({
    fingers   = 3,
    direction = "horizontal",
    action    = "workspace",
})

hl.device({
    name        = "epic-mouse-v1",
    sensitivity = -0.5,
})


---------------------
---- KEYBINDINGS ----
---------------------

local mainMod = "SUPER"

-- Launch default applications
hl.bind("CTRL + ALT + Z", hl.dsp.exec_cmd(terminal))
hl.bind("CTRL + ALT + X", hl.dsp.exec_cmd(fileManager))
hl.bind("CTRL + ALT + B", hl.dsp.exec_cmd(browser))
hl.bind("ALT + SPACE",    hl.dsp.exec_cmd(fileSearch))
hl.bind(mainMod .. " + SPACE", hl.dsp.exec_cmd(menu))
hl.bind(mainMod .. " + E",     hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + R",     hl.dsp.exec_cmd(menu))
hl.bind("Print",               hl.dsp.exec_cmd("flameshot gui"))

-- Window & session controls
hl.bind(mainMod .. " + C", hl.dsp.window.close())
hl.bind(mainMod .. " + M", hl.dsp.exec_cmd("command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'"))
hl.bind(mainMod .. " + V", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen({ mode = 0 }))
hl.bind(mainMod .. " + P", hl.dsp.window.pseudo())
hl.bind(mainMod .. " + J", hl.dsp.window.pseudo())

-- Move focus with mainMod + arrow keys
hl.bind(mainMod .. " + left",  hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + up",    hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + down",  hl.dsp.focus({ direction = "down" }))

-- Move window with mainMod + SHIFT + arrow keys
hl.bind(mainMod .. " + SHIFT + left",  hl.dsp.window.move({ direction = "left" }))
hl.bind(mainMod .. " + SHIFT + right", hl.dsp.window.move({ direction = "right" }))
hl.bind(mainMod .. " + SHIFT + up",    hl.dsp.window.move({ direction = "up" }))
hl.bind(mainMod .. " + SHIFT + down",  hl.dsp.window.move({ direction = "down" }))

-- Switch workspaces with mainMod + [0-9] & move active window with mainMod + SHIFT + [0-9]
for i = 1, 10 do
    local key = i % 10
    hl.bind(mainMod .. " + " .. key,         hl.dsp.focus({ workspace = i }))
    hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

-- Special workspace (scratchpad)
hl.bind(mainMod .. " + S",         hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))

-- Scroll through existing workspaces with mainMod + scroll
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))

-- Move/resize windows with mainMod + LMB/RMB and dragging
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Laptop multimedia keys for volume and LCD brightness
hl.bind("XF86AudioRaiseVolume",  hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume",  hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),      { locked = true, repeating = true })
hl.bind("XF86AudioMute",         hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),     { locked = true, repeating = true })
hl.bind("XF86AudioMicMute",      hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),   { locked = true, repeating = true })
hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("brightnessctl -d amdgpu_bl2 set +5%"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("bash -c 'cur=$(brightnessctl -d amdgpu_bl2 -m | cut -d, -f4 | tr -d %); [ $cur -gt 5 ] && brightnessctl -d amdgpu_bl2 set 5%- || brightnessctl -d amdgpu_bl2 set 5%'"), { locked = true, repeating = true })

-- Requires playerctl
hl.bind("XF86AudioNext",  hl.dsp.exec_cmd("playerctl next"),       { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay",  hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev",  hl.dsp.exec_cmd("playerctl previous"),   { locked = true })


--------------------------------
---- WINDOWS AND WORKSPACES ----
--------------------------------

hl.window_rule({
    name           = "suppress-maximize-events",
    match          = { class = ".*" },
    suppress_event = "maximize",
})

hl.window_rule({
    name  = "fix-xwayland-drags",
    match = {
        class      = "^$",
        title      = "^$",
        xwayland   = true,
        float      = true,
        fullscreen = false,
        pin        = false,
    },
    no_focus = true,
})

hl.window_rule({
    name  = "move-hyprland-run",
    match = { class = "hyprland-run" },
    move  = "20 monitor_h-120",
    float = true,
})

hl.window_rule({
    name    = "thunar-glass",
    match   = { class = "^(thunar|Thunar)$" },
    opacity = "0.88 0.82",
})

hl.bind("SUPER + W", hl.dsp.exec_cmd("~/.local/bin/wallpaper-picker.sh"))

hl.bind("SUPER + ESCAPE", hl.dsp.exec_cmd("~/.local/bin/power-menu.sh"))

-- Frosted glass blur for Wayland layers (Rofi, Waybar, SwayNC)
hl.layer_rule({
    name        = "glass-layers",
    match       = { namespace = "^(rofi|waybar|swaync-control-center|swaync-notification-window)$" },
    blur        = true,
    ignore_alpha = 0.25,
})

-- Keep browser & fullscreen media crisp at 100% opacity
hl.window_rule({
    name    = "brave-opaque",
    match   = { class = "^(brave-browser|Brave-browser)$" },
    opacity = "1.0 0.96",
})

hl.window_rule({
    name    = "fullscreen-opaque",
    match   = { fullscreen = true },
    opacity = "1.0 1.0",
})

hl.bind("SUPER + N", hl.dsp.exec_cmd("swaync-client -t -sw"))

-- Floating Cava Audio Visualizer
hl.window_rule({
    name         = "music-controller",
    no_shadow    = true,
    match        = { class = "^(music-ctrl)$" },
    float        = true,
    rounding     = 12,
    border_size  = 1,
    border_color = colors.inactive,
    size         = "620 34",
    move         = "650 895",
})

hl.window_rule({
    name         = "cava-visualizer",
    no_shadow    = true,
    match        = { class = "^(cava-vis)$" },
    float        = true,
    rounding     = 14,
    border_size  = 1,
    border_color = colors.inactive,
    size         = "620 125",
    move         = "650 936",
})

hl.bind("SUPER + A", hl.dsp.exec_cmd("/home/sreyaas/.local/bin/hud-launcher.sh"))

hl.workspace_rule({
    workspace = "special:magic",
    gaps_out  = 40,
})

hl.bind(mainMod .. " + L", hl.dsp.exec_cmd("hyprlock"))
