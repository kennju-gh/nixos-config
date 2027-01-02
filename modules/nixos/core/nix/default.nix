{
  username,
  inputs,
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.system.nix;
in
{
  options.my.system.nix = {
    enable = lib.mkEnableOption "nix";

    stateVersion = lib.mkOption {
      type = lib.types.str;
      example = "26.05";
      description = "NixOS state version set at initial installation";
    };
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = cfg.stateVersion != "";
        message = "my.system.nix.stateVersion must not be empty";
      }
    ];

    nix = {
      settings = {
        allowed-users = [
          username
          "root"
        ];
        trusted-users = [
          username
          "root"
        ];
        max-jobs = "auto";
        cores = 0;

        auto-optimise-store = true;
        sandbox = true;
        builders-use-substitutes = true;
        fsync-metadata = false;

        allowed-uris = [
          "github:"
          "gitlab:"
          "git+https:"
          "git+ssh:"
          "https:"
        ];

        connect-timeout = 100;

        substituters = [
          "https://cache.nixos.org"
          "https://nix-community.cachix.org"
          "https://niri.cachix.org"
          "https://noctalia.cachix.org"
        ];
        trusted-public-keys = [
          "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
          "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
          "niri.cachix.org-1:Wv0OmO7PsuocRKzfDoJ3mulSl7Z6oezYhGhR+3W2964="
          "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
        ];

        log-lines = 25;
        show-trace = true;

        experimental-features = [
          "nix-command"
          "flakes"
        ];
      };

      gc = {
        automatic = !config.programs.nh.clean.enable;
        dates = "Sun 15:00";
        options = "--delete-older-than 14d";
      };

      optimise = {
        automatic = true;
        dates = [ "Sun 16:00" ];
      };
    };

    programs.nh = {
      enable = true;
      clean = {
        enable = true;
        dates = "Sun 15:00";
        extraArgs = "--keep 3";
      };
      flake = toString inputs.self;
    };

    systemd.timers = {
      nh-clean.timerConfig.RandomizedDelaySec = "1800";
    };

    services = {
      journald.settings.Journal = {
        SystemMaxUse = "1G";
        MaxRetentionSec = "14day";
      };
      fstrim.enable = true;
    };

    programs.nix-ld.enable = true;

    programs.appimage = {
      enable = true;
      binfmt = true;
    };

    environment.systemPackages = [
      pkgs.nix-tree
    ];

    documentation.man.cache.enable = false;
    nixpkgs.config.allowUnfree = true;
    system.stateVersion = cfg.stateVersion;
  };
}
