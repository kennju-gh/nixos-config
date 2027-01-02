{
  config,
  lib,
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
        "amd"
        "intel"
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

    hardware = {
      graphics = {
        enable = true;
        enable32Bit = true;
      };
      enableRedistributableFirmware = true;
      i2c.enable = true;
      amdgpu.overdrive.enable = cfg.overdrive;
    };

    services.lact.enable = cfg.overdrive;

    environment.sessionVariables = {
      LIBVA_DRIVERS_PATH = "/run/opengl-driver/lib/dri";
    }
    // lib.optionalAttrs (cfg.vendor == "amd") {
      LIBVA_DRIVER_NAME = "radeonsi";
    }
    // lib.optionalAttrs (cfg.vendor == "intel") {
      LIBVA_DRIVER_NAME = "iHD";
    };
  };
}
