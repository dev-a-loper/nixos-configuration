{
  pkgs,
  config,
  ...
}:
let
  notitrans-fa = pkgs.callPackage ./notitrans-fa.nix { };
  notitrans-en = pkgs.callPackage ./notitrans-en.nix { };
  notitrans-dict = pkgs.callPackage ./notitrans-dict.nix { };
  search-select = pkgs.callPackage ./search-select.nix { };

in
{
  target = ".config/hypr/hyprland.lua";
  text = ''
    -- Hyprland config - migrated from Sway
    -- Keybindings and features preserved from Sway config

    ----------------
    ---- MONITORS ----
    ----------------

    -- Will be configured automatically or via hardware-configuration
    hl.monitor({ output = "HDMI-A-1", mode = "preferred", position = "auto", scale = 2.5 })
    hl.monitor({ output = "DP-5", mode = "preferred", position = "auto", scale = 2.5 })
    hl.monitor({ output = "DP-6", mode = "preferred", position = "auto", scale = 2.5 })
    hl.monitor({ output = "eDP-1", mode = "preferred", position = "auto", scale = 1.5 })


    -------------------
    ---- AUTOSTART ----
    -------------------

    hl.on("hyprland.start", function()
        -- NetworkManager applet
        hl.exec_cmd("${pkgs.networkmanagerapplet}/bin/nm-applet --indicator")
        -- Bluetooth
        hl.exec_cmd("${pkgs.blueman}/bin/blueman-applet")
        -- Notifications
        hl.exec_cmd("${pkgs.dunst}/bin/dunst")
        -- Background
        hl.exec_cmd("${pkgs.hyprpaper}/bin/hyprpaper")
        -- Waybar with Hyprland-specific config
        hl.exec_cmd("${pkgs.waybar}/bin/waybar && pkill -SIGUSR1 .waybar-wrapped")
    end)


    -----------------------
    ---- LOOK AND FEEL ----
    -----------------------

    hl.config({
        general = {
            gaps_in = 5,
            gaps_out = 5,
            border_size = 1,

            -- https://wiki.hypr.land/Configuring/Variables/#variable-types for info about colors
            col = {
                active_border = { colors = { "rgba(33ccffee)", "rgba(00ff99ee)" }, angle = 45 },
                inactive_border = "rgba(595959aa)",
            },

            -- Set to true enable resizing windows by clicking and dragging on borders and gaps
            resize_on_border = false,

            -- Please see https://wiki.hypr.land/Configuring/Tearing/ before you turn this on
            allow_tearing = false,

            layout = "dwindle",
        },

        decoration = {
            rounding = 5,
            blur = { enabled = false },
            shadow = { enabled = false },
        },

        animations = {
            enabled = true,
        },

        dwindle = {
            preserve_split = true,
        },

        master = {
            new_status = "slave",
        },

        misc = {
            force_default_wallpaper = 0,
            disable_hyprland_logo = true,
            enable_swallow = true,
            swallow_regex = "^(Alacritty|kitty)$",
        },

        binds = {
            hide_special_on_workspace_change = true,
        },

        xwayland = {
            use_nearest_neighbor = false,
        },
    })

    hl.curve("myBezier", { type = "bezier", points = { { 0.05, 0.9 }, { 0.1, 1.05 } } })
    hl.animation({ leaf = "windows", enabled = true, speed = 7, bezier = "myBezier" })
    hl.animation({ leaf = "windowsOut", enabled = true, speed = 7, bezier = "default", style = "popin 80%" })
    hl.animation({ leaf = "border", enabled = true, speed = 10, bezier = "default" })
    hl.animation({ leaf = "borderangle", enabled = true, speed = 8, bezier = "default" })
    hl.animation({ leaf = "fade", enabled = true, speed = 7, bezier = "default" })
    hl.animation({ leaf = "workspaces", enabled = true, speed = 6, bezier = "default" })

    hl.config({
        input = {
            kb_layout = "us${pkgs.lib.optionalString config.userConfiguration.persianLayout ",ir"}",
            kb_options = "eurosign:e,caps:escape,grp:shifts_toggle",

            follow_mouse = 1,

            sensitivity = 0,

            touchpad = {
                natural_scroll = false,
                tap_to_click = true,
                disable_while_typing = true,
                tap_button_map = "lrm",
                middle_button_emulation = true,
            },
        },
    })


    -------------------
    ---- KEYBINDINGS ----
    -------------------

    -- mainMod = Mod4 (Super/Windows key)
    local mainMod = "SUPER"

    local repeatLocked = { locked = true, repeating = true }
    local repeating = { repeating = true }

    -- Start cmd unless a window with exactly this class is already open
    local function ensureClass(class, cmd)
        if #hl.get_windows({ class = class }) > 0 then
            return
        end
        hl.dispatch(hl.dsp.exec_cmd(cmd))
    end

    -- Switch to a workspace and make sure `class` is running on it
    local function workspaceWith(ws, class, cmd)
        return function()
            if hl.dispatch(hl.dsp.focus({ workspace = ws })).ok then
                ensureClass(class, cmd)
            end
        end
    end

    hl.bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special" }))
    hl.bind(mainMod .. " + S", hl.dsp.workspace.toggle_special())
    hl.bind(mainMod .. " + S", function()
        ensureClass("sterm", "alacritty --class sterm")
    end)

    hl.bind("Super_L", hl.dsp.exec_cmd("pkill -SIGUSR1 .waybar-wrapped"), { transparent = true })
    hl.bind(mainMod .. " + Super_L", hl.dsp.exec_cmd("pkill -SIGUSR2 .waybar-wrapped"), { release = true, transparent = true })

    hl.layer_rule({ match = { namespace = "waybar" }, no_anim = true })
    hl.layer_rule({ match = { namespace = "waybar" }, blur = true })
    -- hl.layer_rule({ match = { namespace = "waybar" }, ignore_alpha = 0 })
    hl.layer_rule({ match = { namespace = "waybar" }, animation = "slide" })

    -- Terminal
    hl.bind(mainMod .. " + Return", hl.dsp.exec_cmd("alacritty --class sterm"))

    -- hl.bind(mainMod .. " + Return", hl.dsp.workspace.toggle_special())
    hl.bind(mainMod .. " + SHIFT + Return", hl.dsp.exec_cmd("alacritty"))

    -- Kill focused window
    hl.bind(mainMod .. " + SHIFT + Q", hl.dsp.window.close())

    -- Application launcher
    hl.bind(mainMod .. " + D", hl.dsp.exec_cmd("rofi -show combi"))
    hl.bind(mainMod .. " + N", hl.dsp.exec_cmd("rofi -show"))

    -- Move focus with vim keys
    hl.bind(mainMod .. " + H", hl.dsp.focus({ direction = "l" }))
    hl.bind(mainMod .. " + L", hl.dsp.focus({ direction = "r" }))
    hl.bind(mainMod .. " + K", hl.dsp.focus({ direction = "u" }))
    hl.bind(mainMod .. " + J", hl.dsp.focus({ direction = "d" }))

    -- Move focus with arrow keys
    hl.bind(mainMod .. " + Left", hl.dsp.focus({ direction = "l" }))
    hl.bind(mainMod .. " + Right", hl.dsp.focus({ direction = "r" }))
    hl.bind(mainMod .. " + Up", hl.dsp.focus({ direction = "u" }))
    hl.bind(mainMod .. " + Down", hl.dsp.focus({ direction = "d" }))

    -- Move windows with vim keys
    hl.bind(mainMod .. " + SHIFT + H", hl.dsp.window.move({ direction = "l" }))
    hl.bind(mainMod .. " + SHIFT + L", hl.dsp.window.move({ direction = "r" }))
    hl.bind(mainMod .. " + SHIFT + K", hl.dsp.window.move({ direction = "u" }))
    hl.bind(mainMod .. " + SHIFT + J", hl.dsp.window.move({ direction = "d" }))

    -- Move windows with arrow keys
    hl.bind(mainMod .. " + SHIFT + Left", hl.dsp.window.move({ direction = "l" }))
    hl.bind(mainMod .. " + SHIFT + Right", hl.dsp.window.move({ direction = "r" }))
    hl.bind(mainMod .. " + SHIFT + Up", hl.dsp.window.move({ direction = "u" }))
    hl.bind(mainMod .. " + SHIFT + Down", hl.dsp.window.move({ direction = "d" }))

    -- Split orientation
    hl.bind(mainMod .. " + O", hl.dsp.layout("togglesplit"))
    hl.bind(mainMod .. " + V", hl.dsp.layout("togglesplit"))
    hl.bind(mainMod .. " + E", hl.dsp.layout("togglesplit"))

    -- Fullscreen
    hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen())

    -- Layouts
    hl.bind(mainMod .. " + W", hl.dsp.group.toggle())

    -- Toggle floating
    hl.bind(mainMod .. " + SHIFT + Z", hl.dsp.window.float())

    -- Focus toggle (tiling/floating)
    hl.bind(mainMod .. " + Z", hl.dsp.window.cycle_next())

    -- Focus parent
    -- Note: Hyprland doesn't have parent/child like i3/sway
    hl.bind(mainMod .. " + A", hl.dsp.focus({ urgent_or_last = true }))

    -- Resize mode
    hl.bind(mainMod .. " + R", hl.dsp.submap("resize"))

    -- Lock screen
    hl.bind(mainMod .. " + SHIFT + M", hl.dsp.exec_cmd("${pkgs.swaylock}/bin/swaylock -f --image ~/.background-image"), repeatLocked)

    -- Reload/Restart/Exit
    hl.bind(mainMod .. " + SHIFT + C", hl.dsp.reload_config())
    hl.bind(mainMod .. " + SHIFT + R", hl.dsp.exec_cmd("systemctl restart --user hyprland"))
    hl.bind(mainMod .. " + SHIFT + E", hl.dsp.exec_cmd("wlogout --protocol layer-shell"))

    -- Workspace switching (with ensure-class)
    hl.bind(mainMod .. " + 1", workspaceWith(1, "glrnvim", "glrnvim"))
    hl.bind(mainMod .. " + 2", workspaceWith(2, "firefox", "firefox"))
    hl.bind(mainMod .. " + 3", workspaceWith(3, "Alacritty", "alacritty"))
    hl.bind(mainMod .. " + 4", workspaceWith(4, "aider", "alacritty --class=aider --config-file=${./alacritty-ai-theme.toml}"))
    hl.bind(mainMod .. " + 5", workspaceWith(5, "org.telegram.desktop", "Telegram"))
    hl.bind(mainMod .. " + 6", hl.dsp.focus({ workspace = 6 }))
    hl.bind(mainMod .. " + 7", hl.dsp.focus({ workspace = 7 }))
    hl.bind(mainMod .. " + 8", hl.dsp.focus({ workspace = 8 }))
    hl.bind(mainMod .. " + 9", hl.dsp.focus({ workspace = 9 }))
    hl.bind(mainMod .. " + 0", hl.dsp.focus({ workspace = 10 }))

    -- Move to workspace
    hl.bind(mainMod .. " + SHIFT + 1", hl.dsp.window.move({ workspace = 1 }))
    hl.bind(mainMod .. " + SHIFT + 2", hl.dsp.window.move({ workspace = 2 }))
    hl.bind(mainMod .. " + SHIFT + 3", hl.dsp.window.move({ workspace = 3 }))
    hl.bind(mainMod .. " + SHIFT + 4", hl.dsp.window.move({ workspace = 4 }))
    hl.bind(mainMod .. " + SHIFT + 5", hl.dsp.window.move({ workspace = 5 }))
    hl.bind(mainMod .. " + SHIFT + 6", hl.dsp.window.move({ workspace = 6 }))
    hl.bind(mainMod .. " + SHIFT + 7", hl.dsp.window.move({ workspace = 7 }))
    hl.bind(mainMod .. " + SHIFT + 8", hl.dsp.window.move({ workspace = 8 }))
    hl.bind(mainMod .. " + SHIFT + 9", hl.dsp.window.move({ workspace = 9 }))
    hl.bind(mainMod .. " + SHIFT + 0", hl.dsp.window.move({ workspace = 10 }))

    -- Media keys
    hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("${pkgs.brightnessctl}/bin/brightnessctl set +5%"), repeatLocked)
    hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("${pkgs.brightnessctl}/bin/brightnessctl set 5%-"), repeatLocked)
    hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("pactl set-sink-volume @DEFAULT_SINK@ +10%"), repeatLocked)
    hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("pactl set-sink-volume @DEFAULT_SINK@ -10%"), repeatLocked)
    hl.bind("XF86AudioMute", hl.dsp.exec_cmd("pactl set-sink-mute @DEFAULT_SINK@ toggle"), repeatLocked)
    hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("pactl set-source-mute @DEFAULT_SOURCE@ toggle"), repeatLocked)

    -- Screenshot
    hl.bind("Print", hl.dsp.exec_cmd("HQF_ACTION=temp hyprquickframe"))

    -- Custom scripts
    hl.bind(mainMod .. " + T", hl.dsp.exec_cmd("${notitrans-fa}/bin/notitrans-fa"))
    hl.bind(mainMod .. " + Y", hl.dsp.exec_cmd("${notitrans-en}/bin/notitrans-en"))
    hl.bind(mainMod .. " + G", hl.dsp.exec_cmd("${search-select}/bin/search-select"))
    hl.bind(mainMod .. " + X", hl.dsp.exec_cmd("${notitrans-dict}/bin/notitrans-dict"))
    hl.bind(mainMod .. " + C", hl.dsp.exec_cmd("${pkgs.dunst}/bin/dunstctl history-pop"))

    -- Scroll through existing workspaces with mod+scroll
    hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
    hl.bind(mainMod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }))

    -- Move/resize windows with mainMod + LMB/RMB and dragging
    -- hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
    hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })


    --------------------
    ---- RESIZE SUBMAP ----
    --------------------

    -- relative = true: resize BY x/y pixels, not TO x/y pixels
    hl.define_submap("resize", function()
        hl.bind("H", hl.dsp.window.resize({ x = -10, y = 0, relative = true }), repeating)
        hl.bind("L", hl.dsp.window.resize({ x = 10, y = 0, relative = true }), repeating)
        hl.bind("K", hl.dsp.window.resize({ x = 0, y = -10, relative = true }), repeating)
        hl.bind("J", hl.dsp.window.resize({ x = 0, y = 10, relative = true }), repeating)
        hl.bind("Left", hl.dsp.window.resize({ x = -10, y = 0, relative = true }), repeating)
        hl.bind("Right", hl.dsp.window.resize({ x = 10, y = 0, relative = true }), repeating)
        hl.bind("Up", hl.dsp.window.resize({ x = 0, y = -10, relative = true }), repeating)
        hl.bind("Down", hl.dsp.window.resize({ x = 0, y = 10, relative = true }), repeating)
        hl.bind("escape", hl.dsp.submap("reset"))
        hl.bind("return", hl.dsp.submap("reset"))
        hl.bind(mainMod .. " + R", hl.dsp.submap("reset"))
    end)


    -----------------------------
    ---- WINDOWS AND WORKSPACES ----
    -----------------------------

    -- Workspace assignments
    hl.window_rule({ match = { class = "sterm" }, workspace = "special" })
    hl.window_rule({ match = { class = "glrnvim" }, workspace = "1" })
    hl.window_rule({ match = { class = "firefox" }, workspace = "2" })
    hl.window_rule({ match = { class = "Alacritty" }, workspace = "3" })
    hl.window_rule({ match = { class = "aider" }, workspace = "4" })
    hl.window_rule({ match = { class = "org.telegram.desktop" }, workspace = "5" })
    hl.window_rule({ match = { class = "TelegramDesktop" }, workspace = "5" })

    -- Border size for all windows
    -- hl.window_rule({ match = { class = ".*" }, border_size = 1 })

    -- Ignore maximize requests from apps
    hl.window_rule({ match = { class = ".*" }, suppress_event = "maximize" })

    -- Fix some dragging issues with XWayland

    hl.workspace_rule({ workspace = "w[tv1]s[false]", gaps_out = 0, gaps_in = 0, border_size = 0, no_rounding = true })
    hl.workspace_rule({ workspace = "s[true]", gaps_out = { top = 80, right = 20, bottom = 20, left = 80 }, gaps_in = 10, border_size = 2 })

    -- hl.workspace_rule({ workspace = "w[tv1]s[false]", gaps_out = 0, gaps_in = 0 })
    -- hl.workspace_rule({ workspace = "f[1]s[false]", gaps_out = 0, gaps_in = 0 })
    -- hl.window_rule({ match = { float = false, workspace = "w[tv1]s[false]" }, border_size = 0 })
    -- hl.window_rule({ match = { float = false, workspace = "w[tv1]s[false]" }, rounding = 0 })
    -- hl.window_rule({ match = { float = false, workspace = "f[1]s[false]" }, border_size = 0 })
    -- hl.window_rule({ match = { float = false, workspace = "f[1]s[false]" }, rounding = 0 })


    --------------------
    ---- XWAYLAND ----
    --------------------

    -- Old syntax, inactive, not ported:
    -- windowrulev2=move 0 0,class:(flameshot),title:(flameshot)
    -- windowrulev2=pin,class:(flameshot),title:(flameshot)
    -- windowrulev2=fullscreenstate,class:(flameshot),title:(flameshot)
    -- windowrulev2=float,class:(flameshot),title:(flameshot)


    ----------------------------
    ---- ENVIRONMENT VARIABLES ----
    ----------------------------

    hl.env("XCURSOR_SIZE", "24")
    hl.env("HYPRCURSOR_SIZE", "24")
    hl.env("GDK_SCALE", "1")
    hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
    hl.env("XDG_SESSION_TYPE", "wayland")
    hl.env("MOZ_ENABLE_WAYLAND", "1")
    hl.env("QT_QPA_PLATFORM", "wayland")
  '';
}
