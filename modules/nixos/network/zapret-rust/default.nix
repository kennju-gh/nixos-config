{
  inputs,
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.system.zapret-rust;
in
{
  imports = [
    inputs.zapret-rust.nixosModules.zapret-rust
  ];

  options.my.system.zapret-rust = {
    enable = lib.mkEnableOption "zapret-rust";

    interface = lib.mkOption {
      type = lib.types.str;
      default = "any";
      description = "Network interface for zapret-rust";
    };

    strategy = lib.mkOption {
      type = lib.types.str;
      default = "general.bat";
      description = "Strategy file name for zapret-rust";
    };

    backend = lib.mkOption {
      type = lib.types.enum [
        "nftables"
        "iptables"
      ];
      default = "nftables";
      description = "Firewall backend for zapret-rust";
    };

    gamefilterTcp = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Enable TCP gamefilter for zapret-rust";
    };

    gamefilterUdp = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Enable UDP gamefilter for zapret-rust";
    };
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [
      inputs.zapret-rust.packages.${pkgs.stdenv.hostPlatform.system}.default
    ];

    services.zapret-rust = {
      enable = true;
      nfqwsPackage = pkgs.zapret2;
      interface = cfg.interface;
      strategy = cfg.strategy;
      backend = cfg.backend;
      gamefilterTcp = cfg.gamefilterTcp;
      gamefilterUdp = cfg.gamefilterUdp;
    };
  };
}
