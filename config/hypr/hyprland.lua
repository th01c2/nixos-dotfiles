-- Hyprland configuration (Lua config, Hyprland 0.55+)
-- Converted from hyprland.conf
-- Refer to the wiki for more information.
-- https://wiki.hypr.land/Configuring/Start/

-- Please note not all available settings / options are set here.
-- For a full list, see the wiki

-- You can (and should!!) split this configuration into multiple files
-- Create your files separately and then require them like this:
-- require("myColors")

------------------
---- MONITORS ----
------------------

-- See https://wiki.hypr.land/Configuring/Basics/Monitors/
hl.monitor({
    output   = "HDMI-A-1",
    mode     = "preferred",
    position = "auto",
    scale    = 1,
})

hl.monitor({
    output   = "eDP-1",
    mode     = "2880x1800@90",
    position = "auto",
    scale    = 2,
})

---------------------
---- MY PROGRAMS ----
---------------------

-- See https://wiki.hypr.land/Configuring/Basics/Binds/

-- Set programs that you use
local terminal    = "foot"
local fileManager = "thunar"
local menu        = "fuzzel"

-------------------
---- AUTOSTART ----
-------------------

-- Autostart necessary processes (like notifications daemons, status bars, etc.)
-- See https://wiki.hypr.land/Configuring/Basics/Autostart/
hl.on("hyprland.start", function()
    hl.exec_cmd("hyprpaper")
    hl.exec_cmd("wlsunset -T 4001")
    hl.exec_cmd("nm-applet --indicator")
    hl.exec_cmd("blueman-applet")
    hl.exec_cmd("lxqt-policykit-agent")
    hl.exec_cmd("brightnessctl set 400000")
    hl.exec_cmd("hypridle")
    hl.exec_cmd("systemctl --user start hyprpolkitagent")
    hl.exec_cmd("swaync") -- was "xexec-once" (typo) in hyprland.conf
    hl.exec_cmd("pillbar") -- pillbar startup

    -- Clipboard: keep contents alive after the source window closes
    hl.exec_cmd("wl-clip-persist --clipboard regular")
    -- Clipboard history (text + images)
    hl.exec_cmd("wl-paste --type text --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")
end)

-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------

-- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Environment-variables/
-- hl.env("XCURSOR_THEME", "Bibata-Modern-Classic")
-- hl.env("XCURSOR_SIZE", "19")

-----------------------
----- PERMISSIONS -----
-----------------------

-- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Permissions/
-- Please note permission changes here require a Hyprland restart and are not applied on-the-fly
-- for security reasons

-- hl.config({ ecosystem = { enforce_permissions = true } })

-- hl.permission("/usr/(bin|local/bin)/grim", "screencopy", "allow")
-- hl.permission("/usr/(lib|libexec|lib64)/xdg-desktop-portal-hyprland", "screencopy", "allow")
-- hl.permission("/usr/(bin|local/bin)/hyprpm", "plugin", "allow")

-----------------------
---- LOOK AND FEEL ----
-----------------------

-- Refer to https://wiki.hypr.land/Configuring/Basics/Variables/
hl.config({
    general = {
        gaps_in  = 3,
        gaps_out = 6,

        border_size = 1,

        col = {
            active_border   = { colors = { "0xFFFFFFFF", "0xCCB6B6B6" } },
            inactive_border = "rgba(595959aa)",
        },

        -- Set to true enable resizing windows by clicking and dragging on borders and gaps
        resize_on_border = false,

        -- Please see https://wiki.hypr.land/Configuring/Advanced-and-Cool/Tearing/ before you turn this on
        allow_tearing = false,

        layout = "dwindle",
    },

    decoration = {
        rounding         = 8,
        active_opacity   = 0.98,
        inactive_opacity = 0.98,

        shadow = {
            enabled      = false,
            range        = 4,
            render_power = 3,
            color        = "rgba(1a1a1aee)",
        },

        -- https://wiki.hypr.land/Configuring/Basics/Variables/#blur
        blur = {
            enabled  = false,
            size     = 3,
            passes   = 1,
            vibrancy = 0.1696,
        },
    },

    animations = {
        enabled = true,
    },

    dwindle = {
        preserve_split = true, -- You probably want this
    },

    master = {
        new_status = "master",
    },

    misc = {
        force_default_wallpaper = 0,    -- Set to 0 or 1 to disable the anime mascot wallpapers
        disable_hyprland_logo   = true, -- If true disables the random hyprland logo / anime girl background. :(
    },
})

-- macOS-style curves
hl.curve("macOut",    { type = "bezier", points = { { 0.32, 0.72 }, { 0.0, 1.0 } } })   -- smooth decel (main one)
hl.curve("macSpring", { type = "bezier", points = { { 0.34, 1.35 }, { 0.64, 1.0 } } })  -- slight overshoot, "springy"
hl.curve("macIn",     { type = "bezier", points = { { 0.4, 0.0 },   { 1.0, 1.0 } } })   -- ease-in for closing
hl.curve("macLinear", { type = "bezier", points = { { 0, 0 },       { 1, 1 } } })

hl.animation({ leaf = "global",        enabled = true, speed = 5,   bezier = "macOut" })

-- Windows: open with a springy scale-up, close with quick shrink + fade
hl.animation({ leaf = "windows",       enabled = true, speed = 5,   bezier = "macOut" })
hl.animation({ leaf = "windowsIn",     enabled = true, speed = 5,   bezier = "macSpring", style = "popin 85%" })
hl.animation({ leaf = "windowsOut",    enabled = true, speed = 3.5, bezier = "macIn",     style = "popin 90%" })
hl.animation({ leaf = "windowsMove",   enabled = true, speed = 5,   bezier = "macOut" })

-- Fades
hl.animation({ leaf = "fade",          enabled = true, speed = 4,   bezier = "macOut" })
hl.animation({ leaf = "fadeIn",        enabled = true, speed = 4,   bezier = "macOut" })
hl.animation({ leaf = "fadeOut",       enabled = true, speed = 3,   bezier = "macIn" })

-- Borders
hl.animation({ leaf = "border",        enabled = true, speed = 6,   bezier = "macOut" })
hl.animation({ leaf = "borderangle",   enabled = true, speed = 6,   bezier = "macLinear" })

-- Layers (fuzzel, swaync, pillbar): fade only, so the bar doesn't slide in oddly
hl.animation({ leaf = "layers",        enabled = true, speed = 4,   bezier = "macOut" })
hl.animation({ leaf = "layersIn",      enabled = true, speed = 4,   bezier = "macOut", style = "fade" })
hl.animation({ leaf = "layersOut",     enabled = true, speed = 3,   bezier = "macIn",  style = "fade" })
hl.animation({ leaf = "fadeLayersIn",  enabled = true, speed = 4,   bezier = "macOut" })
hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 3,   bezier = "macIn" })

-- Workspaces: horizontal slide like swiping between Spaces
hl.animation({ leaf = "workspaces",    enabled = true, speed = 5,   bezier = "macOut", style = "slide" })
hl.animation({ leaf = "workspacesIn",  enabled = true, speed = 5,   bezier = "macOut", style = "slide" })
hl.animation({ leaf = "workspacesOut", enabled = true, speed = 5,   bezier = "macOut", style = "slide" })

-- Ref https://wiki.hypr.land/Configuring/Basics/Workspace-Rules/
-- "Smart gaps" / "No gaps when only"
-- uncomment all if you wish to use that.
-- hl.workspace_rule({ workspace = "w[tv1]", gaps_out = 0, gaps_in = 0 })
-- hl.workspace_rule({ workspace = "f[1]",   gaps_out = 0, gaps_in = 0 })
-- hl.window_rule({ border_size = 0, match = { float = false, workspace = "w[tv1]" } })
-- hl.window_rule({ rounding    = 0, match = { float = false, workspace = "w[tv1]" } })
-- hl.window_rule({ border_size = 0, match = { float = false, workspace = "f[1]" } })
-- hl.window_rule({ rounding    = 0, match = { float = false, workspace = "f[1]" } })

---------------
---- INPUT ----
---------------

-- https://wiki.hypr.land/Configuring/Basics/Variables/#input
hl.config({
    input = {
        kb_layout  = "us,ro",
        kb_variant = ",std",
        kb_model   = "",
        kb_options = "grp:alt_shift_toggle",
        kb_rules   = "",

        follow_mouse = 1,

        sensitivity = 0, -- -1.0 - 1.0, 0 means no modification.

        touchpad = {
            natural_scroll = true,
        },
    },
})

-- https://wiki.hypr.land/Configuring/Advanced-and-Cool/Gestures/
-- (the old `gestures { workspace_swipe = ... }` option no longer exists)

-- Example per-device config
-- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Devices/ for more
hl.device({
    name        = "epic-mouse-v1",
    sensitivity = -0.5,
})

---------------------
---- KEYBINDINGS ----
---------------------

-- See https://wiki.hypr.land/Configuring/Basics/Binds/
local mainMod = "SUPER" -- Sets "Windows" key as main modifier

-- Example binds, see https://wiki.hypr.land/Configuring/Basics/Binds/ for more
hl.bind(mainMod .. " + SHIFT + T", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + SHIFT + Q", hl.dsp.window.close())
hl.bind(mainMod .. " + M",         hl.dsp.exit())
hl.bind(mainMod .. " + E",         hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + V",         hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + D",         hl.dsp.exec_cmd(menu))
hl.bind(mainMod .. " + P",         hl.dsp.window.pseudo())
hl.bind(mainMod .. " + J",         hl.dsp.layout("togglesplit")) -- dwindle
hl.bind(mainMod .. " + Z",         hl.dsp.exec_cmd("firefox"))
hl.bind(mainMod .. " + L",         hl.dsp.exec_cmd("hyprlock"))

-- Clipboard history picker (SUPER+V is already used for float toggle)
hl.bind(mainMod .. " + SHIFT + V", hl.dsp.exec_cmd('cliphist list | fuzzel --dmenu | cliphist decode | wl-copy'))

-- Move focus with mainMod + arrow keys
hl.bind(mainMod .. " + left",  hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + up",    hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + down",  hl.dsp.focus({ direction = "down" }))

-- Switch workspaces with mainMod + [0-9]
hl.workspace_rule({ workspace = "1", monitor = "eDP-1",    default = true })
hl.workspace_rule({ workspace = "2", monitor = "HDMI-A-2", default = true })

-- Move active window to a workspace with mainMod + SHIFT + [0-9]
for i = 1, 10 do
    local key = i % 10 -- 10 maps to key 0
    hl.bind(mainMod .. " + " .. key,         hl.dsp.focus({ workspace = i }))
    hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

-- Scroll through existing workspaces with mainMod + scroll
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))

-- Move/resize windows with mainMod + LMB/RMB and dragging
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Laptop multimedia keys for volume and LCD brightness
hl.bind("XF86AudioRaiseVolume",  hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"),   { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume",  hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),         { locked = true, repeating = true })
hl.bind("XF86AudioMute",         hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),        { locked = true, repeating = true })
hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"),                     { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"),                     { locked = true, repeating = true })

-- Control center for Linux
hl.bind("CTRL + SHIFT + Escape", hl.dsp.exec_cmd("missioncenter"))

-- Screenshot
hl.bind("SUPER + SHIFT + P", hl.dsp.exec_cmd('grimblast --freeze save area "$HOME/Pictures/Screenshots/screenshot_$(date +%Y%m%d_%H%M%S).png"'))
-- Record Screen
hl.bind("SUPER + SHIFT + R", hl.dsp.exec_cmd('wl-screenrec -f ~/Videos/region_$(date +%Y%m%d_%H%M%S).mp4 -g "$(slurp)" --low-power=off'))

--------------------------------
---- WINDOWS AND WORKSPACES ----
--------------------------------

-- See https://wiki.hypr.land/Configuring/Basics/Window-Rules/ for more
-- See https://wiki.hypr.land/Configuring/Basics/Workspace-Rules/ for workspace rules

-- Center and resize the File Upload window
hl.window_rule({
    name  = "windowrule-1",
    match = { title = "^(File Upload)$" },
    float = true,
    center = true,
})

hl.window_rule({
    name  = "windowrule-2",
    match = { title = "^(File Upload)$" }, -- Adjust size as desired (width height)
    size  = { 600, 400 },
})

-- Float Firefox windows with no title (commonly notifications)
hl.window_rule({
    name  = "windowrule-3",
    match = { class = "^(firefox)$", title = "^$" },
    float = true,
})

hl.window_rule({
    name   = "firefox-opaque",
    match  = { class = "^(firefox)$" },
    opaque = true,
})

hl.config({
    xwayland = {
        force_zero_scaling = true,
    },
})

hl.window_rule({
    name   = "foot-opaque",
    match  = { class = "^(foot)$" },
    opaque = true,
})
