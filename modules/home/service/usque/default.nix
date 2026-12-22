{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.home.usque;
  configDir = "${config.xdg.configHome}/usque";
  configFile = "${configDir}/config.json";

  initScript = pkgs.writeShellScript "usque-init" ''
    set -euo pipefail
    mkdir -p "${configDir}"
    if [ ! -s "${configFile}" ]; then
      ${pkgs.usque}/bin/usque register --accept-tos -c "${configFile}"
    fi
  '';

  endpointArg = lib.optionalString (cfg.endpoint != null) " -e ${lib.escapeShellArg cfg.endpoint}";
in
{
  options.my.home.usque = {
    enable = lib.mkEnableOption "usque Cloudflare WARP MASQUE SOCKS5 proxy";

    mode = lib.mkOption {
      type = lib.types.enum [
        "l4-socks"
        "socks"
      ];
      default = "l4-socks";
      description = "SOCKS proxy mode (l4-socks is faster for TCP-only browser traffic)";
    };

    bindAddress = lib.mkOption {
      type = lib.types.str;
      default = "127.0.0.1";
      description = "Local address to bind the SOCKS5 proxy";
    };

    port = lib.mkOption {
      type = lib.types.port;
      default = 1080;
      description = "Local port to bind the SOCKS5 proxy";
    };

    endpoint = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      example = "162.159.192.1:2408";
      description = "Optional custom Cloudflare WARP endpoint IP:port";
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = [ pkgs.usque ];

    systemd.user.services.usque = {
      Unit = {
        Description = "Usque Cloudflare WARP MASQUE SOCKS5 Proxy";
        StartLimitIntervalSec = 0;
      };

      Service = {
        Type = "simple";
        Environment = [ "GOMEMLIMIT=512MiB" ];

        ExecStartPre = "${initScript}";
        ExecStart = "${pkgs.usque}/bin/usque ${cfg.mode} -c ${configFile} -b ${cfg.bindAddress} -p ${toString cfg.port}${endpointArg}";

        Restart = "on-failure";
        RestartSec = "5s";
      };

      Install = {
        WantedBy = [ "default.target" ];
      };
    };
  };
}
