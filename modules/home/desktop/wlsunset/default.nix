{
  config,
  lib,
  ...
}:
let
  cfg = config.my.home.wlsunset;
in
{
  options.my.home.wlsunset = {
    enable = lib.mkEnableOption "wlsunset";

    sunrise = lib.mkOption {
      type = lib.types.str;
      default = "07:00";
      description = "Time to switch to day temperature (HH:MM)";
    };

    sunset = lib.mkOption {
      type = lib.types.str;
      default = "20:00";
      description = "Time to switch to night temperature (HH:MM)";
    };

    dayTemp = lib.mkOption {
      type = lib.types.int;
      default = 6500;
      description = "Daytime color temperature in Kelvin";
    };

    nightTemp = lib.mkOption {
      type = lib.types.int;
      default = 3800;
      description = "Nighttime color temperature in Kelvin";
    };

    duration = lib.mkOption {
      type = lib.types.int;
      default = 900;
      description = "Transition duration in seconds";
    };
  };

  config = lib.mkIf cfg.enable {
    services.wlsunset = {
      enable = true;

      sunrise = cfg.sunrise;
      sunset = cfg.sunset;

      temperature = {
        day = cfg.dayTemp;
        night = cfg.nightTemp;
      };

      extraOptions = [
        "-d"
        (toString cfg.duration)
      ];
    };
  };
}
