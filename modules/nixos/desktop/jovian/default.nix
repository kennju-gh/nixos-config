{
  inputs,
  config,
  lib,
  ...
}:
let
  cfg = config.my.system.jovian;
in
{
  imports = [
    inputs.jovian.nixosModules.default
  ];

  options.my.system.jovian = {
    enable = lib.mkEnableOption "jovian";

    user = lib.mkOption {
      type = lib.types.str;
      description = "User for Jovian Steam session";
    };

    desktopSession = lib.mkOption {
      type = lib.types.str;
      default = "niri";
      description = "Desktop session to switch to from Game Mode";
    };
  };

  config = lib.mkIf cfg.enable {
    jovian = {
      hardware.has.amd.gpu = true;
      steam = {
        enable = true;
        autoStart = true;
        user = cfg.user;
        desktopSession = cfg.desktopSession;
      };
      steamos = {
        enableZram = false; # using zswap + swapfile from swap module
        enableEarlyOOM = false; # using systemd-oomd from oomd module
      };
      decky-loader.enable = true;
    };
  };
}
