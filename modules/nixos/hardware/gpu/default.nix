{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.system.gpu;
in
{
  options.my.system.gpu = {
    enable = lib.mkEnableOption "gpu";

    vendor = lib.mkOption {
      type = lib.types.enum [
        "intel"
        "amd"
      ];
      example = "amd";
      description = "GPU vendor for early KMS initrd modules";
    };

    overdrive = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Enable AMD GPU overdrive and LACT daemon";
    };
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = !cfg.overdrive || cfg.vendor == "amd";
        message = ''overdrive requires my.system.gpu.vendor = "amd"'';
      }
    ];

    boot.initrd.kernelModules =
      lib.optional (cfg.vendor == "amd") "amdgpu" ++ lib.optional (cfg.vendor == "intel") "i915";

    hardware.graphics = {
      enable = true;
      enable32Bit = true;
    };

    hardware.enableRedistributableFirmware = true;

    hardware.amdgpu.overdrive.enable = cfg.overdrive;

    environment.systemPackages = lib.mkIf cfg.overdrive [
      pkgs.lact
    ];

    systemd = lib.mkIf cfg.overdrive {
      packages = [
        pkgs.lact
      ];

      services.lactd = {
        wantedBy = [ "multi-user.target" ];
      };
    };
  };
}
