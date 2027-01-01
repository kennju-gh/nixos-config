{
  inputs,
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.system.luciole;
  luciolePackage = inputs.luciole.packages.${pkgs.stdenv.hostPlatform.system}.default;
in
{
  imports = [
    inputs.luciole.nixosModules.default
  ];

  options.my.system.luciole = {
    enable = lib.mkEnableOption "luciole";
  };

  config = lib.mkIf cfg.enable {
    programs.luciole = {
      enable = true;
      package = luciolePackage;
    };

    environment.systemPackages = [
      pkgs.wsdd
    ];

    xdg.portal.extraPortals = [
      luciolePackage
    ];

    services = {
      gvfs.enable = true;
      usbmuxd.enable = true;
      udisks2 = {
        enable = true;
        mountOnMedia = true;
      };
    };

    xdg.terminal-exec = {
      enable = true;
      settings = {
        default = [
          "kitty.desktop"
        ];
      };
    };

    environment.sessionVariables = {
      GIO_USE_VFS = "gvfs";
      GVFS_DISABLE_FUSE = "0";
    };
  };
}
