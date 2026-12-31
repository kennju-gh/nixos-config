{
  config,
  lib,
  ...
}:
let
  cfg = config.my.system.niri;
in
{
  options.my.system.niri = {
    enable = lib.mkEnableOption "niri";
  };

  config = lib.mkIf cfg.enable {
    programs.niri.enable = true;

    programs.uwsm.waylandCompositors.niri = lib.mkIf config.my.system.uwsm.enable {
      binPath = "/run/current-system/sw/bin/niri-session";
      prettyName = "Niri";
    };
  };
}
