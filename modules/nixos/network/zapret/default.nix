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
    environment.etc = {
      "zapret/bin".source = ./config/bin;
      "zapret/lists".source = ./config/lists;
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
      tcpPorts = [
        "80"
        "443"
        "2053"
        "2083"
        "2087"
        "2096"
        "8443"
      ];

      params = [
        # YouTube (QUIC / UDP 443)
        "--filter-udp=443"
        "--hostlist=/etc/zapret/lists/list-general.txt"
        "--dpi-desync=fake"
        "--dpi-desync-repeats=6"
        "--dpi-desync-fake-quic=/etc/zapret/bin/quic_initial_www_google_com.bin"
        "--new"

        # Google / YouTube (TCP 443)
        "--filter-tcp=443"
        "--hostlist=/etc/zapret/lists/list-google.txt"
        "--dpi-desync=fake,multidisorder"
        "--dpi-desync-split-pos=1,midsld"
        "--dpi-desync-repeats=6"
        "--dpi-desync-fooling=ts,badseq"
        "--dpi-desync-fake-tls=/etc/zapret/bin/tls_clienthello_max_ru.bin"
        "--new"

        # Discord Voice (UDP)
        "--filter-udp=19294-19344,50000-65535"
        "--dpi-desync=fake"
        "--dpi-desync-any-protocol=1"
        "--dpi-desync-cutoff=n3"
        "--dpi-desync-repeats=2"
        "--dpi-desync-fake-unknown-udp=/etc/zapret/bin/ACTIVE_DISCORD_UDP.bin"
        "--new"

        # Discord Media & Signaling (TCP)
        "--filter-tcp=443,2053,2083,2087,2096,8443"
        "--hostlist-domains=discord.com,discord.gg,discord.media,discordapp.com,discordapp.net"
        "--dpi-desync=fake,multidisorder"
        "--dpi-desync-split-pos=1,midsld"
        "--dpi-desync-repeats=6"
        "--dpi-desync-fooling=ts,badseq"
        "--dpi-desync-fake-tls=/etc/zapret/bin/tls_clienthello_max_ru.bin"
        "--new"

        # Other (TCP 80, 443)
        "--filter-tcp=80,443"
        "--hostlist=/etc/zapret/lists/list-general.txt"
        "--dpi-desync=fake,multidisorder"
        "--dpi-desync-split-pos=1,midsld"
        "--dpi-desync-repeats=6"
        "--dpi-desync-fooling=ts,badseq"
        "--dpi-desync-fake-tls=/etc/zapret/bin/tls_clienthello_max_ru.bin"
      ];
    };
  };
}
