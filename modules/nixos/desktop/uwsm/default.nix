{
  config,
  lib,
  ...
}:
let
  cfg = config.my.system.uwsm;
in
{
  options.my.system.uwsm = {
    enable = lib.mkEnableOption "uwsm";
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = config.programs.uwsm.waylandCompositors != { };
        message = "my.system.uwsm requires at least one Wayland compositor registered in programs.uwsm.waylandCompositors";
      }
    ];

    programs.uwsm.enable = true;
  };
}
