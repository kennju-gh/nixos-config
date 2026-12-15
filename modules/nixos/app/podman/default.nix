{
  username,
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.system.podman;
in
{
  options.my.system.podman = {
    enable = lib.mkEnableOption "podman";
  };

  config = lib.mkIf cfg.enable {
    virtualisation.podman = {
      enable = true;
      dockerCompat = false;
      defaultNetwork.settings.dns_enabled = true;
    };

    environment.systemPackages = [
      pkgs.podman-compose
    ];

    fileSystems."/home/${username}/.local/share/containers/storage" = {
      device = "/.podman";
      fsType = "none";
      options = [
        "bind"
        "noatime"
        "x-systemd.requires-mounts-for=/.podman"
        "x-systemd.requires-mounts-for=/home/${username}/.local/share/containers"
      ];
    };

    systemd.tmpfiles.rules = [
      "d /var/lib/containers/storage 0700 root root - -"
      "h /var/lib/containers/storage - - - - +C"
      "d /.podman 0700 ${username} users - -"
      "h /.podman - - - - +C"
      "d /home/${username}/.local 0755 ${username} users - -"
      "d /home/${username}/.local/share 0755 ${username} users - -"
      "d /home/${username}/.local/share/containers 0700 ${username} users - -"
      "d /home/${username}/.local/share/containers/storage 0700 ${username} users - -"
    ];

    systemd.services.podman = {
      unitConfig.RequiresMountsFor = [ "/var/lib/containers/storage" ];
      after = [ "systemd-tmpfiles-setup.service" ];
      requires = [ "systemd-tmpfiles-setup.service" ];
    };
  };
}
