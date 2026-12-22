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
      printf "y\n" | ${pkgs.usque}/bin/usque register -c "${configFile}"
    fi
  '';
in
{
  options.my.home.usque = {
    enable = lib.mkEnableOption "usque";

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
        WorkingDirectory = configDir;
        Environment = [ "GOMEMLIMIT=512MiB" ];

        ExecStartPre = "${initScript}";
        ExecStart = "${pkgs.usque}/bin/usque socks -c ${configFile} -b ${cfg.bindAddress} -p ${toString cfg.port}";

        Restart = "on-failure";
        RestartSec = "5s";
      };

      Install = {
        WantedBy = [ "default.target" ];
      };
    };
  };
}
