{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.system.zapret2;
in
{
  options.my.system.zapret2 = {
    enable = lib.mkEnableOption "zapret2";
  };

  config = lib.mkIf cfg.enable {
    environment.etc = {
      "zapret2/lists".source = ./configs/lists;
    };

    services.zapret2 = {
      enable = true;
      package = pkgs.zapret2;

      profiles = {
        discord-voice = {
          priority = 100;
          parameters = [
            "--filter-udp=50000-65535"
            "--filter-l7=discord,stun"
            "--payload=discord_ip_discovery,stun"
            "--lua-desync=fake:blob=0x00000000000000000000000000000000:repeats=6"
          ];
        };

        discord-media = {
          priority = 200;
          hosts.include = [
            "discord.com"
            "discord.gg"
            "discord.media"
            "discordapp.com"
            "discordapp.net"
          ];
          parameters = [
            "--filter-tcp=443,2053,2083,2087,2096,8443"
            "--filter-l7=tls"
            "--payload=tls_client_hello"
            "--lua-desync=fake:blob=fake_default_tls:tcp_ts_up:repeats=6"
            "--lua-desync=multidisorder:pos=1,midsld"
          ];
        };

        youtube-ui = {
          priority = 300;
          hosts.include = [
            "youtube.com"
            "youtubei.googleapis.com"
            "ytimg.com"
          ];
          parameters = [
            "--filter-tcp=443"
            "--filter-l7=tls"
            "--payload=tls_client_hello"
            "--lua-desync=multisplit:pos=10,midsld:seqovl=1"
          ];
        };

        youtube-video = {
          priority = 400;
          hosts.include = [ "googlevideo.com" ];
          parameters = [
            "--filter-tcp=443"
            "--filter-l7=tls"
            "--payload=tls_client_hello"
            "--out-range=-s34228"
            "--lua-desync=fake:blob=fake_default_tls:badsum:tls_mod=rnd,dupsid,sni=rzd.ru:repeats=4"
            "--lua-desync=multidisorder:pos=1,sniext+1,host+1,midsld-2,midsld,midsld+2,endhost-1"
          ];
        };

        youtube-quic = {
          priority = 500;
          hosts.include = [
            "googlevideo.com"
            "youtube.com"
          ];
          parameters = [
            "--filter-udp=443"
            "--filter-l7=quic"
            "--payload=quic_initial"
            "--lua-desync=fake:blob=fake_default_quic:repeats=6"
          ];
        };

        general = {
          priority = 1500;
          parameters = [
            "--filter-tcp=80,443"
            "--filter-l7=http,tls"
            "--hostlist=/etc/zapret2/lists/list-general.txt"
            "--lua-desync=fake:blob=fake_default_tls:tcp_ts_up:repeats=6"
            "--lua-desync=multidisorder:pos=1,midsld"
          ];
        };
      };

      firewall = {
        interfaces = [ "enp6s0" ];
        maxPackets = 16;
        queue = 200;
        desyncFwmark = "0x40000000";
      };
    };
  };
}
