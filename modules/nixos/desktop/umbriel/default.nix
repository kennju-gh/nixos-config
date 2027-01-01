{
  inputs,
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.system.umbriel;
  umbrielPackage = inputs.umbriel.packages.${pkgs.stdenv.hostPlatform.system}.default;
in
{
  imports = [
    inputs.umbriel.nixosModules.default
  ];

  options.my.system.umbriel = {
    enable = lib.mkEnableOption "umbriel";
  };

  config = lib.mkIf cfg.enable {
    programs.umbriel = {
      enable = true;
      package = umbrielPackage;
    };

    services.gnome.gnome-keyring.enable = true;

    programs.uwsm.waylandCompositors.umbriel = lib.mkIf config.my.system.uwsm.enable {
      binPath = "/run/current-system/sw/bin/start-umbriel";
      prettyName = "Umbriel";
    };
  };
}
