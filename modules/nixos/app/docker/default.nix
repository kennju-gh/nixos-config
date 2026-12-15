{
  config,
  lib,
  ...
}:
let
  cfg = config.my.system.docker;
in
{
  options.my.system.docker = {
    enable = lib.mkEnableOption "docker";
  };

  config = lib.mkIf cfg.enable {
    virtualisation.docker = {
      enable = true;
      storageDriver = "overlay2";
    };

    systemd.tmpfiles.rules = [
      "d /var/lib/docker 0711 root root - -"
      "h /var/lib/docker - - - - +C"
    ];

    systemd.services.docker = {
      unitConfig.RequiresMountsFor = [ "/var/lib/docker" ];
      after = [ "systemd-tmpfiles-setup.service" ];
      requires = [ "systemd-tmpfiles-setup.service" ];
    };
  };
}
