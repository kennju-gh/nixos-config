{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.system.zapret;
in
{
  options.my.system.zapret = {
    enable = lib.mkEnableOption "zapret";
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = !config.my.system.zapret2.enable && !config.my.system.zapret-discord-youtube.enable;
        message = "Only one zapret module (zapret, zapret2, or zapret-discord-youtube) can be enabled at a time.";
      }
    ];

    environment.etc = {
      "zapret/bin".source = ./configs/bin;
      "zapret/list".source = ./configs/list;
    };

    services.zapret = {
      enable = true;
      package = pkgs.zapret;

      udpSupport = true;
      udpPorts = [
        "443"
        "19294:19344"
        "50000:65535"
      ];

      params = [
        # YouTube (QUIC / UDP 443)
        "--filter-udp=443"
        "--hostlist=/etc/zapret/list/list-google.txt"
        "--dpi-desync=fake"
        "--dpi-desync-repeats=6"
        "--dpi-desync-fake-quic=/etc/zapret/bin/quic_initial_www_google_com_2.bin"
        "--new"

        # Google / YouTube (TCP 443)
        "--filter-tcp=443"
        "--hostlist=/etc/zapret/list/list-google.txt"
        "--ip-id=zero"
        "--dpi-desync=hostfakesplit"
        "--dpi-desync-repeats=4"
        "--dpi-desync-fooling=ts"
        "--dpi-desync-hostfakesplit-mod=host=www.google.com"
        "--new"

        # Discord Voice (UDP)
        "--filter-udp=19294-19344,50000-65535"
        "--dpi-desync=fake"
        "--dpi-desync-any-protocol=1"
        "--dpi-desync-cutoff=n3"
        "--dpi-desync-repeats=2"
        "--dpi-desync-fake-unknown-udp=/etc/zapret/bin/ACTIVE_DISCORD_UDP.bin"
        "--new"

        # Discord Media (TCP)
        "--filter-tcp=443,2053,2083,2087,2096,8443"
        "--hostlist=/etc/zapret/list/list-discord.txt"
        "--dpi-desync=fake,multidisorder"
        "--dpi-desync-split-pos=1,midsld"
        "--dpi-desync-repeats=6"
        "--dpi-desync-fooling=ts,badseq"
        "--dpi-desync-fake-tls=/etc/zapret/bin/tls_clienthello_max_ru.bin"
        "--new"

        # Other (TCP 80, 443)
        "--filter-tcp=80,443"
        "--hostlist=/etc/zapret/list/list-general.txt"
        "--dpi-desync=fake,multidisorder"
        "--dpi-desync-split-pos=1,midsld"
        "--dpi-desync-repeats=6"
        "--dpi-desync-fooling=ts,badseq"
        "--dpi-desync-fake-tls=/etc/zapret/bin/tls_clienthello_max_ru.bin"
      ];
    };
  };
}
