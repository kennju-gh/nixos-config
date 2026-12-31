{
  osConfig,
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.home.waybar;
  isNiri = osConfig.my.system.niri.enable;
  isUmbriel = osConfig.my.system.umbriel.enable;
  hasTomat = config.my.home.tomat.enable;
  hasCalcurse = config.my.home.calcurse.enable;
  hasCpuTemp = cfg.hwmon.cpu != null;
  hasGpuTemp = cfg.hwmon.gpu != null;
in
{
  options.my.home.waybar = {
    enable = lib.mkEnableOption "waybar";

    output = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      description = "Target monitor output for Waybar";
    };

    hwmon = {
      cpu = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Path to CPU temperature sensor in sysfs";
      };

      gpu = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Path to GPU temperature sensor in sysfs";
      };
    };
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = isNiri || isUmbriel;
        message = "my.home.waybar requires either my.system.niri.enable or my.system.umbriel.enable";
      }
      {
        assertion = osConfig.my.system.pipewire.enable;
        message = "my.home.waybar requires my.system.pipewire.enable = true";
      }
      {
        assertion = config.my.home.fuzzel.enable;
        message = "my.home.waybar requires my.home.fuzzel.enable = true";
      }
      {
        assertion = config.my.home.wlogout.enable;
        message = "my.home.waybar requires my.home.wlogout.enable = true";
      }
      {
        assertion = config.my.home.kitty.enable;
        message = "my.home.waybar requires my.home.kitty.enable = true";
      }
      {
        assertion = cfg.output == null || cfg.output != "";
        message = "my.home.waybar.output must not be empty when set";
      }
      {
        assertion = !hasCpuTemp || config.my.home.btop.enable;
        message = "my.home.waybar.hwmon.cpu requires my.home.btop.enable = true";
      }
      {
        assertion = !hasGpuTemp || config.my.home.nvtop.enable;
        message = "my.home.waybar.hwmon.gpu requires my.home.nvtop.enable = true";
      }
    ];

    xdg.configFile."waybar/scripts/toggle-audio.sh" = {
      source = ./scripts/toggle-audio.sh;
      executable = true;
    };

    xdg.configFile."waybar/scripts/toggle-inhibit.sh" = {
      source = ./scripts/toggle-inhibit.sh;
      executable = true;
    };

    xdg.configFile."waybar/scripts/toggle-vpn.sh" = {
      source = ./scripts/toggle-vpn.sh;
      executable = true;
    };

    xdg.configFile."waybar/scripts/umbriel-workspace.sh" = lib.mkIf isUmbriel {
      source = ./scripts/umbriel-workspace.sh;
      executable = true;
    };

    xdg.configFile."waybar/scripts/umbriel-language.sh" = lib.mkIf isUmbriel {
      source = ./scripts/umbriel-language.sh;
      executable = true;
    };

    home.packages = lib.optional isUmbriel pkgs.jq;

    programs.waybar = {
      enable = true;
      systemd.enable = true;

      settings = {
        mainBar = {
          layer = "top";
          position = "top";
          height = 34;
          spacing = 2;

          modules-left = lib.flatten [
            "custom/power"
            (lib.optional isNiri "niri/workspaces")
            (lib.optional isUmbriel "custom/workspaces")
            "mpris"
          ];
          modules-center = [ "clock" ];
          modules-right = lib.flatten [
            "tray"
            (lib.optional hasTomat "custom/tomat")
            (lib.optional isNiri "niri/language")
            (lib.optional isUmbriel "custom/language")
            (lib.optional hasCpuTemp "temperature#cpu")
            (lib.optional hasGpuTemp "temperature#gpu")
            "wireplumber#source"
            "wireplumber#sink"
            "custom/vpn"
            "custom/inhibit"
          ];

          "custom/power" = {
            format = "";
            tooltip = false;
            "on-click" = "fuzzel";
            "on-click-right" = "wlogout";
          };

          "mpris" = {
            "player-order" = [
              "mpd"
              "firefox"
              "mpv"
            ];
            "format" = "{player_icon} {dynamic}";
            "format-paused" = "{status_icon} {dynamic}";
            "player-icons" = {
              "default" = "󰀘";
              "mpd" = "";
              "firefox" = "󰈹";
              "mpv" = "";
            };
            "status-icons" = {
              "paused" = "";
            };
            "dynamic-order" = [
              "artist"
              "title"
            ];
            "on-click" = "kitty -e rmpc";
            "on-click-right" = "playerctl play-pause";
            "on-scroll-up" = "playerctl -a pause; playerctl -p mpd play";
            "on-scroll-down" = "playerctl -a pause; playerctl -p firefox play";
            "dynamic-separator" = " - ";
            "artist-len" = 40;
            "title-len" = 60;
            "dynamic-len" = 100;
          };

          "clock" = {
            format = "{:%a %d.%m.%Y ~ %H:%M}";
            tooltip = false;
            on-click = lib.mkIf hasCalcurse "kitty --app-id floating-calcurse -e calcurse";
          };

          "tray" = {
            "icon-size" = 14;
            spacing = 14;
            cursor = true;
          };

          "wireplumber#source" = {
            "node-type" = "Audio/Source";
            format = "{volume}%";
            "format-muted" = " {volume}%";
            "on-click" = "kitty -e wiremix";
            "on-click-right" = "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle";
            "on-scroll-up" = "wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SOURCE@ 2%+";
            "on-scroll-down" = "wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SOURCE@ 2%-";
            "scroll-step" = 2.0;
          };

          "wireplumber#sink" = {
            format = "{volume}%";
            "format-muted" = "xx%";
            "on-click" = "${config.home.homeDirectory}/.config/waybar/scripts/toggle-audio.sh";
            "on-click-right" = "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle";
            "on-scroll-up" = "wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 2%+";
            "on-scroll-down" = "wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 2%-";
            "scroll-step" = 2.0;
          };

          "custom/vpn" = {
            exec = "${config.home.homeDirectory}/.config/waybar/scripts/toggle-vpn.sh --status";
            signal = 9;
            format = "{}";
            on-click = "${config.home.homeDirectory}/.config/waybar/scripts/toggle-vpn.sh";
            return-type = "json";
            tooltip-format = "VPN";
          };

          "custom/inhibit" = {
            exec = "${config.home.homeDirectory}/.config/waybar/scripts/toggle-inhibit.sh --status";
            signal = 8;
            format = "{}";
            on-click = "${config.home.homeDirectory}/.config/waybar/scripts/toggle-inhibit.sh";
            return-type = "json";
            tooltip-format = "Inhibitor";
          };
        }
        // lib.optionalAttrs isNiri {
          "niri/workspaces" = {
            disable-scroll = true;
            all-outputs = true;
            format = "●";
            format-icons = {
              active = "●";
            };
          };

          "niri/language" = {
            format = "{}";
            format-en = "🇺🇸";
            format-ru = "🇷🇺";
            tooltip = false;
          };
        }
        // lib.optionalAttrs isUmbriel {
          "custom/workspaces" = {
            exec = "${config.home.homeDirectory}/.config/waybar/scripts/umbriel-workspace.sh '${config.lib.stylix.colors.withHashtag.base0E}' '${config.lib.stylix.colors.withHashtag.base03}'";
            return-type = "json";
            tooltip = false;
          };

          "custom/language" = {
            exec = "${config.home.homeDirectory}/.config/waybar/scripts/umbriel-language.sh";
            tooltip = false;
            "on-click" = "umbriel msg keyboard-layout-next";
          };
        }
        // lib.optionalAttrs (cfg.output != null) {
          output = cfg.output;
        }
        // lib.optionalAttrs hasTomat {
          "custom/tomat" = {
            exec = "tomat status";
            interval = 1;
            return-type = "json";
            format = "{text}";
            tooltip = true;
            on-click = "tomat toggle";
            on-click-right = "tomat skip";
            on-click-middle = "tomat stop";
          };
        }
        // lib.optionalAttrs hasCpuTemp {
          "temperature#cpu" = {
            "hwmon-path" = cfg.hwmon.cpu;
            "format" = "{temperatureC}°C";
            "interval" = 2;
            "on-click" = "kitty -e btop";
          };
        }
        // lib.optionalAttrs hasGpuTemp {
          "temperature#gpu" = {
            "hwmon-path" = cfg.hwmon.gpu;
            "format" = "{temperatureC}°C";
            "interval" = 2;
            "on-click" = "kitty -e nvtop";
          }
          // lib.optionalAttrs osConfig.my.system.gpu.overdrive {
            "on-click-right" = "lact";
          };
        };
      };

      style = lib.mkAfter ''
        * {
          font-family: "FiraCode Nerd Font", "Symbols Nerd Font", "Fira Sans";
          font-size: 14px;
          font-weight: bold;
          min-height: 0;
        }

        #custom-power {
          margin-left: 6px;
          margin-right: 12px;
          font-size: 28px;
          color: @base0E;
        }

        .modules-left #workspaces button,
        .modules-center #workspaces button,
        .modules-right #workspaces button {
          padding: 0 2px;
          color: @base03;
          border-bottom: none;
          border: none;
          border-radius: 0;
          box-shadow: none;
          text-shadow: none;
          background: transparent;
        }

        .modules-left #workspaces button.focused,
        .modules-left #workspaces button.active,
        .modules-center #workspaces button.focused,
        .modules-center #workspaces button.active,
        .modules-right #workspaces button.focused,
        .modules-right #workspaces button.active {
          border-bottom: none;
          color: @base0E;
        }

        .modules-left #workspaces button:hover,
        .modules-center #workspaces button:hover,
        .modules-right #workspaces button:hover {
          border-bottom: none;
          color: @base09;
        }

        #custom-workspaces {
          padding: 0 2px;
          margin-right: 6px;
        }

        #mpris {
          margin-left: 2px;
          color: @base0A;
        }

        #mpris.paused {
          color: @base05;
        }

        #tray {
          margin-right: 11px;
        }

        #custom-language {
          margin-left: 10px;
          margin-right: 6px;
        }

        #temperature.cpu,
        #temperature#cpu {
          color: @base0B;
        }

        #temperature.gpu,
        #temperature#gpu {
          color: @base0D;
        }

        #custom-vpn {
          margin-left: 4px;
          margin-right: 5px;
          color: @base0E;
        }

        #custom-inhibit {
          margin-right: 5px;
          color: @base0E;
        }
      '';
    };
  };
}
