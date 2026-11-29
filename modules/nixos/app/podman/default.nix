{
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
  };
}
