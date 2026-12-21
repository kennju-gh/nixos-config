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
      "zapret2/bin".source = ./configs/bin;
      "zapret2/ipset".source = ./configs/ipset;
      "zapret2/list".source = ./configs/list;
    };

    services.zapret2 = {
      enable = true;
      package = pkgs.zapret2;

      profiles = {
        discord-voice = {
          priority = 50;
          parameters = [
            "--lua-init=@${pkgs.zapret2}/share/zapret2/lua/zapret-auto.lua"
            "--filter-udp=19294-19344,50000-65535"
            "--out-range=-n3"
            "--blob=discord_udp:@/etc/zapret2/bin/ACTIVE_DISCORD_UDP.bin"
            "--lua-desync=fake:blob=discord_udp:repeats=2"
          ];
        };

        discord-media = {
          priority = 200;
          parameters = [
            "--hostlist=/etc/zapret2/list/list-discord.txt"
            "--filter-tcp=443,2053,2083,2087,2096,8443"
            "--filter-l7=tls"
            "--payload=tls_client_hello"
            "--blob=tls_max_ru:@/etc/zapret2/bin/tls_clienthello_max_ru.bin"
            "--lua-desync=fake:blob=tls_max_ru:tcp_ts=-600000:tcp_seq=-10000:repeats=6"
            "--lua-desync=multidisorder:pos=1,midsld"
          ];
        };

        youtube-quic = {
          priority = 290;
          parameters = [
            "--filter-udp=443"
            "--hostlist=/etc/zapret2/list/list-google.txt"
            "--filter-l7=quic"
            "--payload=quic_initial"
            "--blob=quic_google2:@/etc/zapret2/bin/quic_initial_www_google_com_2.bin"
            "--lua-desync=fake:blob=quic_google2:repeats=6"
          ];
        };

        youtube-tcp-wssize = {
          priority = 295;
          parameters = [
            "--ipset=/etc/zapret2/ipset/ipset-googlevideo-wssize.txt"
            "--filter-tcp=443"
            "--out-range=-s34228"
            "--lua-desync=wssize:wsize=1:scale=6"
            "--payload=tls_client_hello"
            "--lua-desync=multidisorder:pos=2,midsld:seqovl=1:seqovl_pattern=fake_default_tls"
          ];
        };

        youtube-tcp = {
          priority = 300;
          parameters = [
            "--hostlist=/etc/zapret2/list/list-google.txt"
            "--filter-tcp=443"
            "--out-range=-s34228"
            "--in-range=-s5556"
            "--payload=all"
            "--lua-desync=circular:fails=3:time=60"
            "--in-range=x"
            "--payload=tls_client_hello"
            "--lua-desync=multidisorder:pos=midsld:strategy=1"
            "--lua-desync=fake:blob=fake_default_tls:tcp_md5:tls_mod=rnd,dupsid,padencap:repeats=1:strategy=2"
            "--lua-desync=hostfakesplit:ip_autottl=-1,3-20:repeats=1:strategy=3"
            "--lua-desync=fakedsplit:pos=midsld:ip_autottl=-1,3-20:repeats=1:strategy=4:final"
          ];
        };

        steam-quic = {
          priority = 1400;
          parameters = [
            "--hostlist=/etc/zapret2/list/list-steam.txt"
            "--filter-udp=443"
            "--filter-l7=quic"
            "--payload=quic_initial"
            "--blob=quic_steam:@/etc/zapret2/bin/quic_initial_steamcommunity_com.bin"
            "--lua-desync=fake:blob=quic_steam:repeats=6"
          ];
        };

        general = {
          priority = 1500;
          parameters = [
            "--hostlist=/etc/zapret2/list/list-cloudflare.txt"
            "--hostlist=/etc/zapret2/list/list-steam.txt"
            "--filter-tcp=80,443"
            "--filter-l7=http,tls"
            "--lua-desync=fake:blob=tls_max_ru:tcp_ts=-600000:tcp_seq=-10000:repeats=6"
            "--lua-desync=multidisorder:pos=1,midsld"
          ];
        };
      };

      firewall = {
        interfaces = [ "enp6s0" ];
        maxPackets = 16;
      };
    };
  };
}
