{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.system.environment;
in
{
  options.my.system.environment = {
    enable = lib.mkEnableOption "environment";
  };

  config = lib.mkIf cfg.enable {
    programs.dconf.enable = true;

    services.dbus = {
      enable = true;
      packages = [
        pkgs.gcr_4
      ];
    };

    systemd.user.services.gcr-ssh-agent.enable = false;
    systemd.user.sockets.gcr-ssh-agent.enable = false;

    environment.sessionVariables = {
      GTK_A11Y = "none";
      NO_AT_BRIDGE = "1";

      NIXOS_OZONE_WL = "1";
      ELECTRON_OZONE_PLATFORM_HINT = "auto";
    };

    xdg.portal = {
      enable = true;
      extraPortals = [
        pkgs.xdg-desktop-portal-gtk
      ];
    };
  };
}
