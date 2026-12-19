{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.system.zapret2;

  generalHosts = [
    "cloudflare-ech.com"
    "encryptedsni.com"
    "cloudflareinsights.com"
    "cloudflarestream.com"
    "cloudfront.net"
    "frankerfacez.com"
    "ffzap.com"
    "betterttv.net"
    "7tv.app"
    "7tv.io"
    "live-video.net"
    "twitch.tv"
    "ttvnw.net"
    "jtvnw.net"
    "steampowered.com"
    "steamcommunity.com"
    "steamstatic.com"
    "steamcontent.com"
    "steamvideo.com"
    "akamaihd.net"
    "steam-chat.com"
    "steamgames.com"
    "steamusercontent.com"
    "steamdeck.com"
  ];

  youtubeHosts = [
    "google.com"
    "google.ru"
    "googleapis.com"
    "gstatic.com"
    "googleusercontent.com"
    "ggpht.com"
    "youtube.com"
    "youtu.be"
    "ytimg.com"
    "youtube-nocookie.com"
    "youtubekids.com"
    "googlevideo.com"
  ];
in
{
  options.my.system.zapret2 = {
    enable = lib.mkEnableOption "zapret2";
  };

  config = lib.mkIf cfg.enable {
    environment.etc = {
      "zapret2/bin".source = ./configs/bin;
    };

    services.zapret2 = {
      enable = true;
      package = pkgs.zapret2;

      profiles = {
        discord-voice = {
          priority = 100;
          parameters = [
            "--filter-udp=19294-19344,50000-65535"
            "--filter-l7=discord,stun"
            "--payload=discord_ip_discovery,stun"
            "--blob=discord_udp:@/etc/zapret2/bin/ACTIVE_DISCORD_UDP.bin"
            "--lua-desync=fake:blob=discord_udp:repeats=6"
          ];
        };

        discord-media = {
          priority = 200;
          hosts.include = [
            "dis.gd"
            "discord-attachments-uploads-prd.storage.googleapis.com"
            "discord.app"
            "discord.co"
            "discord.com"
            "discord.design"
            "discord.dev"
            "discord.gift"
            "discord.gifts"
            "discord.gg"
            "discord.media"
            "discord.new"
            "discord.store"
            "discord.status"
            "discord-activities.com"
            "discordactivities.com"
            "discordapp.com"
            "discordapp.net"
            "discordcdn.com"
            "discordmerch.com"
            "discordpartygames.com"
            "discordsays.com"
            "discordsez.com"
            "discordstatus.com"
          ];
          parameters = [
            "--filter-tcp=443,2053,2083,2087,2096,8443"
            "--filter-l7=tls"
            "--payload=tls_client_hello"
            "--blob=tls_max_ru:@/etc/zapret2/bin/tls_clienthello_max_ru.bin"
            "--lua-desync=fake:blob=tls_max_ru:tcp_ts_up:tcp_seq=-10000:repeats=6"
            "--lua-desync=multidisorder:pos=1,midsld"
          ];
        };

        youtube-quic = {
          priority = 290;
          hosts.include = youtubeHosts;
          parameters = [
            "--filter-udp=443"
            "--filter-l7=quic"
            "--payload=quic_initial"
            "--blob=quic_google2:@/etc/zapret2/bin/quic_initial_www_google_com_2.bin"
            "--blob=quic_google3:@/etc/zapret2/bin/quic_initial_www_google_com_3.bin"
            "--lua-desync=fake:blob=quic_google2:repeats=4"
            "--lua-desync=fake:blob=quic_google3:repeats=1"
            "--lua-desync=udplen:increment=32:min=1200:max=1300"
          ];
        };

        youtube-ui = {
          priority = 300;
          hosts.include = [
            "google.com"
            "google.ru"
            "googleapis.com"
            "gstatic.com"
            "googleusercontent.com"
            "ggpht.com"
            "youtube.com"
            "youtu.be"
            "ytimg.com"
            "youtube-nocookie.com"
            "youtubekids.com"
          ];
          parameters = [
            "--filter-tcp=443"
            "--filter-l7=tls"
            "--payload=tls_client_hello"
            "--lua-desync=multidisorder:pos=2,midsld:seqovl=1"
          ];
        };

        youtube-video = {
          priority = 400;
          hosts.include = [ "googlevideo.com" ];
          parameters = [
            "--filter-tcp=443"
            "--filter-l7=tls"
            "--payload=tls_client_hello"
            "--lua-desync=multidisorder:pos=1,sniext+1,host+1,midsld-2,midsld,midsld+2,endhost-1"
          ];
        };

        steam-quic = {
          priority = 1400;
          hosts.include = generalHosts;
          parameters = [
            "--filter-udp=443"
            "--filter-l7=quic"
            "--payload=quic_initial"
            "--blob=quic_steam:@/etc/zapret2/bin/quic_initial_steamcommunity_com.bin"
            "--lua-desync=fake:blob=quic_steam:repeats=6"
          ];
        };

        general = {
          priority = 1500;
          hosts.include = generalHosts;
          parameters = [
            "--filter-tcp=80,443"
            "--filter-l7=http,tls"
            "--lua-desync=fake:blob=tls_max_ru:tcp_ts_up:tcp_seq=-10000:repeats=6"
            "--lua-desync=multidisorder:pos=1,midsld"
          ];
        };
      };

      firewall = {
        interfaces = [ "enp6s0" ];
        maxPackets = 64;
      };
    };
  };
}
