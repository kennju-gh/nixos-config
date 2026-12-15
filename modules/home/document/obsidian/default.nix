{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.home.obsidian;
in
{
  options.my.home.obsidian = {
    enable = lib.mkEnableOption "obsidian";
  };

  config = lib.mkIf cfg.enable {
    home.packages = [
      pkgs.obsidian
    ];

    systemd.user.tmpfiles.rules = [
      "d ${config.home.homeDirectory}/Documents 0755 - - -"
      "d ${config.home.homeDirectory}/Documents/IDDQD 0755 - - -"
    ];
  };
}
