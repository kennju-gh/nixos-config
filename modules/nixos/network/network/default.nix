{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.system.network;
in
{
  options.my.system.network = {
    enable = lib.mkEnableOption "network";

    hostName = lib.mkOption {
      type = lib.types.str;
      default = "nixos";
      description = "System hostname";
    };
  };

  config = lib.mkIf cfg.enable {
    networking = {
      hostName = cfg.hostName;
      networkmanager = {
        enable = true;
        dns = "systemd-resolved";
        connectionConfig = {
          "ipv4.ignore-auto-dns" = true;
          "ipv6.ignore-auto-dns" = true;
        };
      };
      enableIPv6 = false;

      useDHCP = lib.mkDefault true;
      firewall.checkReversePath = "loose";
    };

    services.resolved = {
      enable = true;
      settings.Resolve = {
        DNS = [
          "1.1.1.1#cloudflare-dns.com"
          "1.0.0.1#cloudflare-dns.com"
        ];
        FallbackDNS = [
          "9.9.9.9#dns.quad9.net"
          "149.112.112.112#dns.quad9.net"
        ];
        DNSSEC = "true";
        Domains = [ "~." ];
        DNSOverTLS = "true";
      };
    };

    programs.ssh = {
      startAgent = false;
      enableAskPassword = false;
      extraConfig = ''
        Host *
          ServerAliveInterval 60
          ServerAliveCountMax 3
          TCPKeepAlive yes
          ConnectTimeout 30
          AddKeysToAgent yes
      '';
    };

    environment.systemPackages = [
      pkgs.networkmanagerapplet
      pkgs.wireguard-tools
    ];

    environment.shellAliases = {
      sshtest = "ssh -o ConnectTimeout=5 -o BatchMode=yes";
    };

    environment.etc."ssl/cert.pem".source = "/etc/ssl/certs/ca-bundle.crt";
  };
}
