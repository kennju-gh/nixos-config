{
  output = {
    "eDP-1" = {
      mode = "1920x1080@60.000";
      scale = 1.0;
      position = [
        0
        0
      ];
      focus_at_startup = true;
    };
  };

  input = {
    touchpad = {
      tap = true;
      natural_scroll = true;
      dwt = true;
      accel_profile = "flat";
      sensitivity = -0.3;
    };

    mouse = {
      accel_profile = "flat";
      sensitivity = -0.3;
    };
  };

  window_rule = [
    {
      match = {
        app_id = "qalculate-gtk";
      };
      default_floating = true;
    }
    {
      match = {
        app_id = "floating-calcurse";
      };
      default_floating = true;
      default_floating_size = {
        width = 0.55;
        height = 0.60;
      };
    }
    {
      match = {
        app_id = "code";
      };
      default_maximize = true;
    }
    {
      match = {
        app_id = "obsidian";
      };
      default_maximize = true;
    }
  ];

  keybinds = {
    "Mod+Alt+N" = {
      action = "spawn pkill -USR1 ^wlsunset$";
      repeat = false;
    };
    "XF86Calculator" = {
      action = "spawn qalculate-gtk";
      repeat = false;
    };
  };
}
