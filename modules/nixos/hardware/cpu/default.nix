{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.system.cpu;
in
{
  options.my.system.cpu = {
    enable = lib.mkEnableOption "cpu";

    vendor = lib.mkOption {
      type = lib.types.enum [
        "intel"
        "amd"
      ];
      example = "amd";
      description = "CPU vendor for microcode and thermal sensor modules";
    };
  };

  config = lib.mkIf cfg.enable {
    hardware.cpu = {
      intel.updateMicrocode = cfg.vendor == "intel";
      amd.updateMicrocode = cfg.vendor == "amd";
    };

    boot.kernelModules =
      lib.optional (cfg.vendor == "amd") "k10temp" ++ lib.optional (cfg.vendor == "intel") "coretemp";

    services.udev.extraRules = ''
      SUBSYSTEM=="powercap", ACTION=="add|change", KERNEL=="intel-rapl:*", RUN+="${pkgs.coreutils}/bin/chgrp wheel /sys/%p/energy_uj", RUN+="${pkgs.coreutils}/bin/chmod g+r /sys/%p/energy_uj"
    '';
  };
}
