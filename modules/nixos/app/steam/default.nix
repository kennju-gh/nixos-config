{
  username,
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.system.steam;
in
{
  options.my.system.steam = {
    enable = lib.mkEnableOption "steam";
  };

  config = lib.mkIf cfg.enable {
    programs = {
      steam = {
        enable = true;
        remotePlay.openFirewall = true;
        dedicatedServer.openFirewall = false;
        extraCompatPackages = [ pkgs.proton-ge-bin ];
        extraPackages = lib.optionals (!config.my.system.jovian.enable) [
          pkgs.gamescope
        ];
      };

      gamemode = {
        enable = true;
      };

      gamescope = lib.mkIf (!config.my.system.jovian.enable) {
        enable = true;
        capSysNice = true;
      };
    };

    systemd.tmpfiles.rules = [
      "d /.steam 0770 ${username} users - -"
      "h /.steam - - - - +C"
      "d /home/${username}/.local 0755 ${username} users - -"
      "d /home/${username}/.local/share 0755 ${username} users - -"
      "d /home/${username}/.local/share/Steam 0770 ${username} users - -"
    ];

    fileSystems."/home/${username}/.local/share/Steam" = {
      device = "/.steam";
      fsType = "none";
      options = [
        "bind"
        "noatime"
        "x-systemd.requires-mounts-for=/.steam"
        "x-systemd.requires-mounts-for=/home/${username}/.local/share"
      ];
    };
  };
}
