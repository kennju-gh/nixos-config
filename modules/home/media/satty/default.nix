{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.home.satty;
in
{
  options.my.home.satty = {
    enable = lib.mkEnableOption "satty";
  };

  config = lib.mkIf cfg.enable {
    home.packages = [
      pkgs.satty
    ];

    xdg.configFile."satty/config.toml".text = ''
      [general]
      fullscreen = false
      early-exit = true
      copy-command = "wl-copy"
      save-after-copy = true
    '';
  };
}
