{
  inputs,
  config,
  lib,
  ...
}:
let
  cfg = config.my.system.zapret-discord-youtube;
in
{
  imports = [
    inputs.zapret-discord-youtube.nixosModules.withTestTools
  ];

  options.my.system.zapret-discord-youtube = {
    enable = lib.mkEnableOption "zapret-discord-youtube";
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = !config.my.system.zapret.enable && !config.my.system.zapret2.enable;
        message = "Only one zapret module (zapret, zapret2, or zapret-discord-youtube) can be enabled at a time.";
      }
    ];

    services.zapret-discord-youtube = {
      enable = true;
      configName = "general (ALT4)";
      youtubeWs = "ws-disorder2";
      gameFilter = "null";
      ipv6 = false;

      listGeneral = [
        # Twitch & Emotes
        "frankerfacez.com"
        "ffzap.com"
        "betterttv.net"
        "7tv.app"
        "7tv.io"
        "localizeapi.com"
        "klipy.com"
        "live-video.net"
        "twitch.tv"
        "ttvnw.net"
        "jtvnw.net"

        # Steam
        "steampowered.com"
        "steamcommunity.com"
        "steamstatic.com"
        "steamcontent.com"
        "steam-chat.com"
        "steamgames.com"
        "steamusercontent.com"
        "steamdeck.com"
      ];
    };
  };
}
