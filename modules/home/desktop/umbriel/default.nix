{
  inputs,
  osConfig,
  config,
  lib,
  ...
}:
let
  cfg = config.my.home.umbriel;
  colors = config.lib.stylix.colors.withHashtag;

  profileSettings =
    {
      desktop = import ./profiles/desktop.nix;
      laptop = import ./profiles/laptop.nix;
      console = import ./profiles/console.nix;
    }
    .${cfg.profile} or { };

  baseSettings = {
    general = {
      mod_key = "Super";
      show_cheatsheet = false;
      focus_on_activate = false;
      honor_restored_maximize = true;
    };

    hot_corners.top_left.enabled = false;

    overview = {
      close_buttons = false;
      titles = false;
      switcher = {
        style = "grid";
        show_app_icon = false;
        show_caption = true;
        show_count = false;
        show_all_outputs = true;
        current_workspace_only = false;
        mru = true;
      };
    };

    appearance = {
      prefer_no_csd = true;
      border_width = 2;
      outer_border_width = 0;
      corner_radius = 0;
      shadow = {
        enabled = true;
        softness = 30;
        offset_x = 0;
        offset_y = 5;
      };
    };

    colors = {
      accent_primary = "${colors.base0E}ff";
      accent_secondary = "${colors.base0A}ff";
      background = "${colors.base00}f2";
      backdrop = "${colors.base00}ff";
      text_primary = "${colors.base05}ff";
      text_muted = "${colors.base03}ff";
      error = "${colors.base0F}ff";
      warning = "${colors.base0A}ff";
      insert_hint = "${colors.base0E}66";
      shadow = "${colors.base00}80";
      border = {
        focused = "${colors.base0E}ff";
        unfocused = "${colors.base03}ff";
      };
      overview = {
        badge = "${colors.base0E}ff";
        background_tint = "${colors.base00}40";
        workspace_background = "${colors.base00}66";
      };
      tab_bar = {
        active = "${colors.base0E}ff";
        active_text = "${colors.base00}ff";
        active_unfocused = "${colors.base02}ff";
        active_unfocused_text = "${colors.base05}ff";
        background = "${colors.base01}ff";
        tab_gap = "${colors.base00}ff";
        text = "${colors.base04}ff";
        urgent = "${colors.base0F}ff";
        urgent_text = "${colors.base00}ff";
      };
    };

    layout = {
      mode = "scrolling";
      gap = 4;
      extent_presets = [
        0.33333
        0.5
        0.66667
      ];
      scrolling = {
        default_extent_fraction = 0.5;
        title_bar_pan = true;
      };
    };

    screenshot = {
      path = "~/Picture/Screenshot/Screenshot from %Y-%m-%d %H-%M-%S.png";
      save_to_file = true;
      copy_to_clipboard = true;
    };

    input = {
      keyboard = {
        layout = "us,ru";
        options = "grp:alt_shift_toggle,compose:ralt,ctrl:nocaps";
        numlock_toggle = true;
      };
      touchpad = {
        tap = true;
        natural_scroll = true;
      };
    };

    animation = {
      enabled = true;

      windows_in = {
        enabled = true;
        style = "popin";
        duration_ms = 100;
        curve = "easeoutexpo";
      };

      windows_out = {
        enabled = true;
        style = "popin";
        duration_ms = 100;
        curve = "easeoutquad";
      };

      windows_move = {
        enabled = true;
        curve = "spring:1,600";
      };

      windows_resize = {
        enabled = true;
        curve = "spring:1,600";
      };

      overview = {
        enabled = true;
        duration_ms = 100;
        curve = "easeoutexpo";
      };

      layers = {
        enabled = true;
        duration_ms = 100;
        curve = "easeoutexpo";
      };
    };

    window_rule = [
      {
        match = {
          app_id = "^xdg-desktop-portal-gtk$";
        };
        default_floating = true;
        default_maximize = false;
        default_floating_size = {
          width = 0.40;
          height = 0.50;
        };
      }
      {
        match = {
          app_id = "^dev\\.noctalia\\.luciole-chooser$";
        };
        default_floating = true;
        default_maximize = false;
        default_floating_size = {
          width = 0.40;
          height = 0.50;
        };
      }
      {
        match = {
          app_id = "^dev\\.noctalia\\.UmbrielSharePicker$";
        };
        default_floating = true;
        default_maximize = false;
        default_floating_size = {
          width = 0.35;
          height = 0.50;
        };
      }
      {
        match = {
          app_id = "^firefox$";
          is_dialog = false;
        };
        default_floating = false;
        default_maximize = true;
      }
      {
        match = {
          app_id = "^firefox$";
          title = "^Picture-in-Picture$";
        };
        default_floating = true;
        default_maximize = false;
        default_floating_size = {
          width = 0.25;
          height = 0.25;
        };
      }
      {
        match = {
          app_id = "^steam$";
          title = "^Steam$";
        };
        default_maximize = true;
      }
      {
        match = {
          app_id = [
            "^steam_app_.*"
            "^gamescope$"
          ];
        };
        vrr = "always";
      }
    ];

    keybinds = {
      # Session & System
      "Mod+O" = {
        action = "overview-toggle";
        repeat = false;
      };
      "Mod+Escape" = {
        action = "shortcuts-inhibit-toggle";
        allow_when_inhibited = true;
        repeat = false;
      };
      "Mod+Shift+E" = {
        action = "session-quit";
        repeat = false;
      };
      "Ctrl+Alt+Delete" = {
        action = "spawn systemctl poweroff";
        repeat = false;
      };
      "Ctrl+Alt+End" = {
        action = "spawn systemctl reboot";
        repeat = false;
      };
      "Ctrl+Alt+Home" = {
        action = "spawn systemctl suspend";
        repeat = false;
      };

      # Applications
      "Mod+T" = {
        action = "spawn kitty";
        repeat = false;
      };
      "Mod+D" = {
        action = "spawn fuzzel";
        repeat = false;
      };
      "Mod+E" = {
        action = "spawn luciole";
        repeat = false;
      };
      "Mod+Alt+L" = {
        action = "spawn hyprlock";
        repeat = false;
      };
      "Mod+Alt+P" = {
        action = "spawn wlogout";
        repeat = false;
      };
      "Mod+Q" = {
        action = "window-close";
        repeat = false;
      };

      # Audio, Media & Brightness
      "XF86AudioRaiseVolume" = {
        action = "spawn wpctl set-volume @DEFAULT_AUDIO_SINK@ 0.02+ -l 1.0";
        allow_when_locked = true;
        repeat = false;
      };
      "XF86AudioLowerVolume" = {
        action = "spawn wpctl set-volume @DEFAULT_AUDIO_SINK@ 0.02-";
        allow_when_locked = true;
        repeat = false;
      };
      "XF86AudioMute" = {
        action = "spawn wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle";
        allow_when_locked = true;
        repeat = false;
      };
      "XF86AudioMicMute" = {
        action = "spawn wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle";
        allow_when_locked = true;
        repeat = false;
      };
      "XF86HomePage" = {
        action = "spawn firefox";
        repeat = false;
      };
      "XF86AudioPlay" = {
        action = "spawn playerctl play-pause";
        allow_when_locked = true;
        repeat = false;
      };
      "XF86AudioStop" = {
        action = "spawn playerctl stop";
        allow_when_locked = true;
        repeat = false;
      };
      "XF86AudioPrev" = {
        action = "spawn playerctl previous";
        allow_when_locked = true;
        repeat = false;
      };
      "XF86AudioNext" = {
        action = "spawn playerctl next";
        allow_when_locked = true;
        repeat = false;
      };
      "XF86MonBrightnessUp" = {
        action = "spawn brightnessctl --class=backlight set +10%";
        allow_when_locked = true;
        repeat = false;
      };
      "XF86MonBrightnessDown" = {
        action = "spawn brightnessctl --class=backlight set 10%-";
        allow_when_locked = true;
        repeat = false;
      };

      # Focus
      "Alt+Tab" = "window-switcher-hold";
      "Alt+Shift+Tab" = "window-switcher-hold reverse";
      "Mod+Left" = "window-focus-left";
      "Mod+Down" = "window-focus-down";
      "Mod+Up" = "window-focus-up";
      "Mod+Right" = "window-focus-right";
      "Mod+H" = "window-focus-left";
      "Mod+J" = "window-focus-down";
      "Mod+K" = "window-focus-up";
      "Mod+L" = "window-focus-right";

      # Move windows & columns
      "Mod+Ctrl+Left" = "column-move-left";
      "Mod+Ctrl+Down" = "window-move-down";
      "Mod+Ctrl+Up" = "window-move-up";
      "Mod+Ctrl+Right" = "column-move-right";
      "Mod+Ctrl+H" = "column-move-left";
      "Mod+Ctrl+J" = "window-move-down";
      "Mod+Ctrl+K" = "window-move-up";
      "Mod+Ctrl+L" = "column-move-right";

      "Mod+Home" = "column-focus-first";
      "Mod+End" = "column-focus-last";
      "Mod+Ctrl+Home" = "column-move-to-first";
      "Mod+Ctrl+End" = "column-move-to-last";

      # Monitors
      "Mod+Shift+Left" = "output-focus-left";
      "Mod+Shift+Down" = "output-focus-down";
      "Mod+Shift+Up" = "output-focus-up";
      "Mod+Shift+Right" = "output-focus-right";
      "Mod+Shift+H" = "output-focus-left";
      "Mod+Shift+J" = "output-focus-down";
      "Mod+Shift+K" = "output-focus-up";
      "Mod+Shift+L" = "output-focus-right";

      "Mod+Shift+Ctrl+Left" = "column-move-to-output-left";
      "Mod+Shift+Ctrl+Down" = "column-move-to-output-down";
      "Mod+Shift+Ctrl+Up" = "column-move-to-output-up";
      "Mod+Shift+Ctrl+Right" = "column-move-to-output-right";
      "Mod+Shift+Ctrl+H" = "column-move-to-output-left";
      "Mod+Shift+Ctrl+J" = "column-move-to-output-down";
      "Mod+Shift+Ctrl+K" = "column-move-to-output-up";
      "Mod+Shift+Ctrl+L" = "column-move-to-output-right";

      # Workspaces (relative & wheel)
      "Mod+Page_Down" = "workspace-next";
      "Mod+Page_Up" = "workspace-previous";
      "Mod+U" = "workspace-next";
      "Mod+I" = "workspace-previous";
      "Mod+Ctrl+Page_Down" = "column-move-to-workspace-next";
      "Mod+Ctrl+Page_Up" = "column-move-to-workspace-previous";
      "Mod+Ctrl+U" = "column-move-to-workspace-next";
      "Mod+Ctrl+I" = "column-move-to-workspace-previous";

      "Mod+WheelDown" = "workspace-next";
      "Mod+WheelUp" = "workspace-previous";
      "Mod+Ctrl+WheelDown" = "column-move-to-workspace-next";
      "Mod+Ctrl+WheelUp" = "column-move-to-workspace-previous";
      "Mod+WheelRight" = "window-focus-right";
      "Mod+WheelLeft" = "window-focus-left";
      "Mod+Shift+WheelDown" = "window-focus-right";
      "Mod+Shift+WheelUp" = "window-focus-left";

      # Workspaces (numbered)
      "Mod+1" = "workspace-switch --index 1";
      "Mod+2" = "workspace-switch --index 2";
      "Mod+3" = "workspace-switch --index 3";
      "Mod+4" = "workspace-switch --index 4";
      "Mod+5" = "workspace-switch --index 5";
      "Mod+6" = "workspace-switch --index 6";
      "Mod+7" = "workspace-switch --index 7";
      "Mod+8" = "workspace-switch --index 8";
      "Mod+9" = "workspace-switch --index 9";
      "Mod+Ctrl+1" = "window-move-to-workspace --index 1";
      "Mod+Ctrl+2" = "window-move-to-workspace --index 2";
      "Mod+Ctrl+3" = "window-move-to-workspace --index 3";
      "Mod+Ctrl+4" = "window-move-to-workspace --index 4";
      "Mod+Ctrl+5" = "window-move-to-workspace --index 5";
      "Mod+Ctrl+6" = "window-move-to-workspace --index 6";
      "Mod+Ctrl+7" = "window-move-to-workspace --index 7";
      "Mod+Ctrl+8" = "window-move-to-workspace --index 8";
      "Mod+Ctrl+9" = "window-move-to-workspace --index 9";

      # Columns, Sizing & Tabs
      "Mod+Comma" = "window-consume-left";
      "Mod+Period" = "window-consume-right";
      "Mod+R" = "window-cycle-primary-extent";
      "Mod+Shift+R" = "window-cycle-primary-extent-back";
      "Mod+F" = {
        action = "window-toggle-maximize";
        repeat = false;
      };
      "Mod+Shift+F" = {
        action = "window-toggle-fullscreen";
        repeat = false;
      };
      "Mod+M" = {
        action = "window-toggle-maximize-to-edges";
        repeat = false;
      };
      "Mod+C" = "column-center";
      "Mod+Minus" = "window-modify-primary-extent -0.1";
      "Mod+Equal" = "window-modify-primary-extent +0.1";
      "Mod+Shift+Minus" = "window-modify-secondary-extent -0.1";
      "Mod+Shift+Equal" = "window-modify-secondary-extent +0.1";

      "Mod+V" = {
        action = "window-toggle-floating";
        repeat = false;
      };
      "Mod+Shift+V" = {
        action = "window-focus-switch-floating";
        repeat = false;
      };
      "Mod+W" = {
        action = "column-toggle-tabbed";
        repeat = false;
      };

      # Screenshots & Power
      "Print" = {
        action = "screenshot-region";
        repeat = false;
      };
      "Ctrl+Print" = {
        action = "screenshot-all";
        repeat = false;
      };
      "Alt+Print" = {
        action = "screenshot-window";
        repeat = false;
      };
      "Mod+Alt+O" = {
        action = "dpms-off";
        repeat = false;
      };
    };
  };
in
{
  imports = [
    inputs.umbriel.homeModules.default
  ];

  options.my.home.umbriel = {
    enable = lib.mkEnableOption "umbriel";

    profile = lib.mkOption {
      type = lib.types.nullOr (
        lib.types.enum [
          "desktop"
          "laptop"
          "console"
        ]
      );
      default = null;
      description = "Host-specific Umbriel configuration profile";
    };
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = osConfig.my.system.umbriel.enable;
        message = "my.home.umbriel requires my.system.umbriel.enable = true";
      }
    ];

    programs.umbriel = {
      enable = true;
      settings = (lib.recursiveUpdate baseSettings profileSettings) // {
        window_rule = baseSettings.window_rule ++ (profileSettings.window_rule or [ ]);
      };
    };
  };
}
