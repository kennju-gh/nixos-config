{
  username,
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

    desktopSession = lib.mkOption {
      type = lib.types.str;
      default = "niri";
      description = "Desktop session to switch to from Game Mode";
    };
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = cfg.desktopSession != "";
        message = "my.system.jovian.desktopSession must not be empty";
      }
      {
        assertion = !config.my.system.getty.enable;
        message = "jovian requires my.system.getty.enable = false";
      }
      {
        assertion = !config.my.system.uwsm.enable;
        message = "jovian requires my.system.uwsm.enable = false";
      }
      {
        assertion = config.my.system.niri.enable;
        message = "jovian requires my.system.niri.enable = true";
      }
      {
        assertion = config.my.system.swap.enable;
        message = "jovian requires my.system.swap.enable = true";
      }
      {
        assertion = config.my.system.oomd.enable;
        message = "jovian requires my.system.oomd.enable = true";
      }
      {
        assertion = config.my.system.gpu.enable && config.my.system.gpu.vendor == "amd";
        message = ''jovian requires my.system.gpu.enable = true and vendor = "amd"'';
      }
    ];

    jovian = {
      hardware.has.amd.gpu = config.my.system.gpu.enable && config.my.system.gpu.vendor == "amd";
      steam = {
        enable = true;
        autoStart = true;
        user = username;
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
