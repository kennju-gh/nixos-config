{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.system.stylix;
in
{
  options.my.system.stylix = {
    enable = lib.mkEnableOption "stylix";
  };

  config = lib.mkIf cfg.enable {
    stylix = {
      enable = true;
      polarity = "dark";

      base16Scheme = ./sequoia-monochrome-dark.yaml;

      fonts = {
        monospace = {
          package = pkgs.nerd-fonts.fira-code;
          name = "FiraCode Nerd Font";
        };
        sansSerif = {
          package = pkgs.fira-sans;
          name = "Fira Sans";
        };
        serif = {
          package = pkgs.fira-sans;
          name = "Fira Sans";
        };
        emoji = {
          package = pkgs.noto-fonts-color-emoji;
          name = "Noto Color Emoji";
        };
        sizes = {
          popups = 12;
        };
      };

      opacity = {
        terminal = 0.85;
        popups = 0.85;
      };

      icons = {
        enable = true;
        package = pkgs.tela-icon-theme;
        dark = "Tela-grey-dark";
        light = "Tela-grey";
      };

      cursor = {
        package = pkgs.adwaita-icon-theme;
        name = "Adwaita";
        size = 24;
      };

      homeManagerIntegration.autoImport = true;
      homeManagerIntegration.followSystem = true;
    };

    home-manager.sharedModules = [
      {
        stylix.targets.papers.enable = false;
      }
    ];

    fonts.fontconfig.localConf = ''
      <?xml version="1.0"?>
      <!DOCTYPE fontconfig SYSTEM "fonts.dtd">
      <fontconfig>
        <alias>
          <family>monospace</family>
          <accept><family>Symbols Nerd Font</family></accept>
        </alias>
        <alias>
          <family>sans-serif</family>
          <accept><family>Symbols Nerd Font</family></accept>
        </alias>
      </fontconfig>
    '';
  };
}
