{
  output = {
    "HDMI-A-1" = {
      mode = "2560x1440@119.998";
      scale = 1.0;
      position = [
        0
        0
      ];
      focus_at_startup = true;
    };
    "DP-2" = {
      mode = "1920x1080@60.000";
      scale = 1.0;
      position = [
        (-1920)
        180
      ];
    };
  };

  general.xwayland_primary_output = "HDMI-A-1";

  input.mouse = {
    accel_profile = "flat";
    sensitivity = -0.3;
  };

  window_rule = [
    {
      match = {
        app_id = "^qalculate-gtk$";
      };
      default_floating = true;
    }
    {
      match = {
        app_id = "^floating-calcurse$";
      };
      default_floating = true;
      default_floating_size = {
        width = 0.55;
        height = 0.60;
      };
    }
    {
      match = {
        app_id = "^org\\.kde\\.kid3-qt$";
        title = "^Open$";
      };
      default_floating = true;
      default_floating_size = {
        width = 0.40;
        height = 0.50;
      };
    }
    {
      match = {
        app_id = "^python3$";
        title = "^Open Carla Project File$";
      };
      default_floating = true;
      default_floating_size = {
        width = 0.40;
        height = 0.50;
      };
    }
    {
      match = {
        app_id = "^code$";
      };
      default_maximize = true;
    }
    {
      match = {
        app_id = "^md\\.obsidian\\.Obsidian$";
      };
      default_maximize = true;
    }
    {
      match = {
        app_id = "^webcord$";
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
