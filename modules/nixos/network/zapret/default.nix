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

      params = [
        # YouTube (QUIC / UDP 443)
        "--filter-udp=443"
        "--hostlist=/etc/zapret/lists/list-general.txt"
        "--dpi-desync=fake"
        "--dpi-desync-repeats=2"
        "--dpi-desync-fake-quic=/etc/zapret/bin/quic_initial_www_google_com_2.bin"
        "--new"

        # Google (TCP 443 - hostfakesplit)
        "--filter-tcp=443"
        "--hostlist=/etc/zapret/lists/list-google.txt"
        "--dpi-desync=multisplit"
        "--dpi-desync-split-pos=1,sniext+1"
        "--dpi-desync-split-seqovl=1"
        "--dpi-desync-split-seqovl-pattern=/etc/zapret/bin/tls_clienthello_www_google_com_2.bin"
        "--new"

        # Discord (UDP)
        "--filter-udp=19294-19344,50000-50100"
        "--filter-l7=discord,stun"
        "--dpi-desync=fake"
        "--dpi-desync-repeats=2"
        "--dpi-desync-fake-discord=/etc/zapret/bin/ACTIVE_DISCORD_UDP.bin"
        "--dpi-desync-fake-stun=/etc/zapret/bin/ACTIVE_DISCORD_UDP.bin"
        "--new"

        # Discord Media (TCP)
        "--filter-tcp=443,2053,2083,2087,2096,8443"
        "--hostlist-domains=discord.com,discord.gg,discord.media,discordapp.com,discordapp.net"
        "--dpi-desync=multisplit"
        "--dpi-desync-split-pos=1,sniext+1"
        "--dpi-desync-split-seqovl=1"
        "--dpi-desync-split-seqovl-pattern=/etc/zapret/bin/tls_clienthello_www_google_com_2.bin"
        "--new"

        # Other (TCP)
        "--filter-tcp=80,443"
        "--hostlist=/etc/zapret/lists/list-general.txt"
        "--dpi-desync=fake,multidisorder"
        "--dpi-desync-split-pos=1,midsld"
        "--dpi-desync-repeats=2"
        "--dpi-desync-fooling=badseq"
        "--dpi-desync-badseq-increment=10000000"
        "--dpi-desync-fake-tls=/etc/zapret/bin/tls_clienthello_www_google_com_2.bin"
      ];
    };
  };
}
