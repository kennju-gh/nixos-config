{
  config,
  lib,
  ...
}:
let
  cfg = config.my.home.keepassxc;
in
{
  options.my.home.keepassxc = {
    enable = lib.mkEnableOption "keepassxc";
  };

  config = lib.mkIf cfg.enable {
    programs.keepassxc = {
      enable = true;
    };

    systemd.user.tmpfiles.rules = [
      "d ${config.home.homeDirectory}/Documents 0755 - - -"
      "d ${config.home.homeDirectory}/Documents/IDKFA 0700 - - -"
    ];
  };
}
