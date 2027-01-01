{
  osConfig,
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.home.niri;

  hostConfig =
    {
      desktop = ./configs/desktop.kdl;
      laptop = ./configs/laptop.kdl;
      console = ./configs/console.kdl;
    }
    .${cfg.profile} or null;
in
{
  options.my.home.niri = {
    enable = lib.mkEnableOption "niri";

    profile = lib.mkOption {
      type = lib.types.nullOr (
        lib.types.enum [
          "desktop"
          "laptop"
          "console"
        ]
      );
      default = null;
      description = "Host-specific Niri configuration profile";
    };
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = osConfig.my.system.niri.enable;
        message = "my.home.niri requires my.system.niri.enable = true";
      }
    ];

    home.packages = [
      pkgs.xwayland-satellite
    ];

    xdg.configFile."niri/config.kdl".source = ./configs/config.kdl;

    xdg.configFile."niri/host.kdl" = lib.mkIf (hostConfig != null) {
      source = hostConfig;
    };
  };
}
