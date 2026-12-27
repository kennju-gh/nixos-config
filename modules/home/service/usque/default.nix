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
    ${lib.optionalString (cfg.endpointHost != null) ''
      ${pkgs.jq}/bin/jq --arg ip ${lib.escapeShellArg cfg.endpointHost} \
        '.endpoint_v4 = $ip | .endpoint_h2_v4 = $ip' "${configFile}" > "${configFile}.tmp"
      mv "${configFile}.tmp" "${configFile}"
    ''}
  '';

  extraArgs = lib.concatStringsSep " " (
    [ "--local-dns=${lib.boolToString cfg.localDns}" ]
    ++ lib.optional cfg.insecure "--insecure"
    ++ lib.optional (cfg.mode == "socks" && cfg.http2) "--http2"
    ++ lib.optional (
      cfg.mode == "socks" && cfg.sniAddress != null
    ) "-s ${lib.escapeShellArg cfg.sniAddress}"
  );
in
{
  options.my.home.usque = {
    enable = lib.mkEnableOption "usque";

    mode = lib.mkOption {
      type = lib.types.enum [
        "l4-socks"
        "socks"
      ];
      default = "socks";
      description = "SOCKS proxy mode";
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

    endpointHost = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      example = "162.159.198.2";
      description = "Optional custom Cloudflare WARP endpoint IPv4 address";
    };

    connectPort = lib.mkOption {
      type = lib.types.port;
      default = 443;
      example = 2408;
      description = "Remote port for MASQUE connection";
    };

    http2 = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Use HTTP/2 over TCP+TLS instead of HTTP/3 over QUIC in socks mode";
    };

    insecure = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Disable endpoint certificate pinning";
    };

    sniAddress = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      example = "cloudflare.com";
      description = "Optional custom SNI address for MASQUE connection in socks mode";
    };

    localDns = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Resolve target names locally instead of inside the tunnel";
    };
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = cfg.bindAddress != "";
        message = "my.home.usque.bindAddress must not be empty";
      }
      {
        assertion = cfg.endpointHost == null || cfg.endpointHost != "";
        message = "my.home.usque.endpointHost must not be empty when set";
      }
      {
        assertion = !cfg.http2 || cfg.mode == "socks";
        message = ''my.home.usque.http2 requires my.home.usque.mode = "socks"'';
      }
      {
        assertion = cfg.sniAddress == null || cfg.mode == "socks";
        message = ''my.home.usque.sniAddress requires my.home.usque.mode = "socks"'';
      }
    ];

    home.packages = [
      pkgs.usque
    ];

    systemd.user.services.usque = {
      Unit = {
        Description = "Usque Cloudflare WARP MASQUE SOCKS5 Proxy";
        StartLimitIntervalSec = 0;
      };
      Service = {
        Type = "simple";
        Environment = [ "GOMEMLIMIT=512MiB" ];
        ExecStartPre = "${initScript}";
        ExecStart = "${pkgs.usque}/bin/usque ${cfg.mode} -c ${configFile} -b ${cfg.bindAddress} -p ${toString cfg.port} -P ${toString cfg.connectPort} ${extraArgs}";
        Restart = "on-failure";
        RestartSec = "5s";
      };
      Install.WantedBy = [ "default.target" ];
    };
  };
}
