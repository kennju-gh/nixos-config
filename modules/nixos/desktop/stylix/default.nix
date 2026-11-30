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
      autoEnable = false;
      base16Scheme = ./my-sequoia-monochrome-dark.yaml;

      targets = {
        gtk.enable = true;
        qt.enable = true;
        fontconfig.enable = true;
        font-packages.enable = true;
        console.enable = true;
      };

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
        package = pkgs.adwaita-icon-theme;
        dark = "Adwaita";
        light = "Adwaita";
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
        stylix.targets = {
          gtk.enable = true;
          qt.enable = true;
          fontconfig.enable = true;
          font-packages.enable = true;
          waybar.enable = true;
          fuzzel.enable = true;
          mako.enable = true;
          kitty.enable = true;
          neovim.enable = true;
          btop.enable = true;
          fzf.enable = true;
          yazi.enable = true;
          starship.enable = true;
          tmux.enable = true;
          lazygit.enable = true;
          vivid.enable = true;
          firefox.enable = true;
          vesktop.enable = true;
          obsidian.enable = true;
          vscode.enable = true;
          zathura.enable = true;
          foliate.enable = true;
          mpv.enable = true;
          mangohud.enable = true;
        };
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
