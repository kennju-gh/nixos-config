{
  config,
  osConfig,
  lib,
  ...
}:
let
  cfg = config.my.home.xdg-mime;
in
{
  options.my.home.xdg-mime = {
    enable = lib.mkEnableOption "xdg.mimeApps";
    book = lib.mkEnableOption "foliate";
    browser = lib.mkEnableOption "firefox-bin";
    dev = lib.mkEnableOption "neovim";
    file-manager = lib.mkEnableOption "nautilus and file-roller";
    media = lib.mkEnableOption "mpv and imv-dir";
    office = lib.mkEnableOption "libreoffice-qt";
    pdf = lib.mkEnableOption "zathura";
    wine = lib.mkEnableOption "wine";
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = !cfg.book || config.my.home.foliate.enable;
        message = "my.home.xdg-mime.book requires my.home.foliate.enable = true";
      }
      {
        assertion = !cfg.browser || config.my.home.firefox.enable;
        message = "my.home.xdg-mime.browser requires my.home.firefox.enable = true";
      }
      {
        assertion = !cfg.dev || config.my.home.neovim.enable;
        message = "my.home.xdg-mime.dev requires my.home.neovim.enable = true";
      }
      {
        assertion = !cfg.file-manager || osConfig.my.system.nautilus.enable;
        message = "my.home.xdg-mime.file-manager requires my.system.nautilus.enable = true";
      }
      {
        assertion = !cfg.media || (config.my.home.imv.enable && config.my.home.mpv.enable);
        message = "my.home.xdg-mime.media requires my.home.imv.enable = true and my.home.mpv.enable = true";
      }
      {
        assertion = !cfg.office || config.my.home.libreoffice-qt.enable;
        message = "my.home.xdg-mime.office requires my.home.libreoffice-qt.enable = true";
      }
      {
        assertion = !cfg.pdf || config.my.home.zathura.enable;
        message = "my.home.xdg-mime.pdf requires my.home.zathura.enable = true";
      }
      {
        assertion = !cfg.wine || osConfig.my.system.wine.enable;
        message = "my.home.xdg-mime.wine requires my.system.wine.enable = true";
      }
    ];

    xdg.mimeApps = {
      enable = true;

      defaultApplications = lib.mkMerge [
        # Book
        (lib.mkIf cfg.book {
          "application/epub+zip" = [ "com.github.johnfactotum.Foliate.desktop" ];
          "application/x-mobipocket-ebook" = [ "com.github.johnfactotum.Foliate.desktop" ];
          "application/vnd.amazon.ebook" = [ "com.github.johnfactotum.Foliate.desktop" ];
          "application/vnd.amazon.mobi8-ebook" = [ "com.github.johnfactotum.Foliate.desktop" ];
          "application/x-fictionbook+xml" = [ "com.github.johnfactotum.Foliate.desktop" ];
          "application/x-zip-compressed-fb2" = [ "com.github.johnfactotum.Foliate.desktop" ];
          "application/vnd.comicbook+zip" = [ "com.github.johnfactotum.Foliate.desktop" ];
        })

        # Browser
        (lib.mkIf cfg.browser {
          "text/html" = [ "firefox.desktop" ];
          "x-scheme-handler/http" = [ "firefox.desktop" ];
          "x-scheme-handler/https" = [ "firefox.desktop" ];
          "x-scheme-handler/about" = [ "firefox.desktop" ];
          "x-scheme-handler/unknown" = [ "firefox.desktop" ];
        })

        # Dev (Neovim)
        (lib.mkIf cfg.dev {
          "text/plain" = [ "org.neovim.nvim.desktop" ];
          "text/markdown" = [ "org.neovim.nvim.desktop" ];
          "text/csv" = [ "org.neovim.nvim.desktop" ];
          "text/x-shellscript" = [ "org.neovim.nvim.desktop" ];
          "text/x-python" = [ "org.neovim.nvim.desktop" ];
          "text/x-go" = [ "org.neovim.nvim.desktop" ];
          "text/css" = [ "org.neovim.nvim.desktop" ];
          "text/javascript" = [ "org.neovim.nvim.desktop" ];
          "text/x-c" = [ "org.neovim.nvim.desktop" ];
          "text/x-c++" = [ "org.neovim.nvim.desktop" ];
          "text/x-java" = [ "org.neovim.nvim.desktop" ];
          "text/x-rust" = [ "org.neovim.nvim.desktop" ];
          "text/x-php" = [ "org.neovim.nvim.desktop" ];
          "text/x-yaml" = [ "org.neovim.nvim.desktop" ];
          "text/x-toml" = [ "org.neovim.nvim.desktop" ];
          "text/x-xml" = [ "org.neovim.nvim.desktop" ];
          "application/json" = [ "org.neovim.nvim.desktop" ];
          "text/x-dockerfile" = [ "org.neovim.nvim.desktop" ];
          "text/x-nix" = [ "org.neovim.nvim.desktop" ];
          "text/x-terraform" = [ "org.neovim.nvim.desktop" ];
        })

        # File Manager
        (lib.mkIf cfg.file-manager {
          "inode/directory" = [ "org.gnome.Nautilus.desktop" ];
          "application/zip" = [ "org.gnome.FileRoller.desktop" ];
          "application/x-tar" = [ "org.gnome.FileRoller.desktop" ];
          "application/x-7z-compressed" = [ "org.gnome.FileRoller.desktop" ];
          "application/x-rar" = [ "org.gnome.FileRoller.desktop" ];
        })

        # Media
        (lib.mkIf cfg.media {
          "image/png" = [ "imv-dir.desktop" ];
          "image/jpeg" = [ "imv-dir.desktop" ];
          "image/jpg" = [ "imv-dir.desktop" ];
          "image/gif" = [ "imv-dir.desktop" ];
          "image/webp" = [ "imv-dir.desktop" ];
          "image/svg+xml" = [ "imv-dir.desktop" ];
          "image/tiff" = [ "imv-dir.desktop" ];
          "image/bmp" = [ "imv-dir.desktop" ];
          "video/mp4" = [ "mpv.desktop" ];
          "video/x-matroska" = [ "mpv.desktop" ];
          "video/webm" = [ "mpv.desktop" ];
          "audio/mp4" = [ "mpv.desktop" ];
          "audio/x-m4a" = [ "mpv.desktop" ];
          "audio/aac" = [ "mpv.desktop" ];
          "audio/opus" = [ "mpv.desktop" ];
          "video/x-msvideo" = [ "mpv.desktop" ];
          "video/quicktime" = [ "mpv.desktop" ];
          "video/x-flv" = [ "mpv.desktop" ];
          "audio/mpeg" = [ "mpv.desktop" ];
          "audio/flac" = [ "mpv.desktop" ];
          "audio/ogg" = [ "mpv.desktop" ];
          "audio/wav" = [ "mpv.desktop" ];
        })

        # Office
        (lib.mkIf cfg.office {
          "application/vnd.oasis.opendocument.text" = [ "libreoffice-writer.desktop" ];
          "application/msword" = [ "libreoffice-writer.desktop" ];
          "application/vnd.openxmlformats-officedocument.wordprocessingml.document" = [
            "libreoffice-writer.desktop"
          ];
          "application/rtf" = [ "libreoffice-writer.desktop" ];

          "application/vnd.oasis.opendocument.spreadsheet" = [ "libreoffice-calc.desktop" ];
          "application/vnd.ms-excel" = [ "libreoffice-calc.desktop" ];
          "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet" = [
            "libreoffice-calc.desktop"
          ];

          "application/vnd.oasis.opendocument.presentation" = [ "libreoffice-impress.desktop" ];
          "application/vnd.ms-powerpoint" = [ "libreoffice-impress.desktop" ];
          "application/vnd.openxmlformats-officedocument.presentationml.presentation" = [
            "libreoffice-impress.desktop"
          ];
        })

        # PDF
        (lib.mkIf cfg.pdf {
          "application/pdf" = [ "org.pwmt.zathura.desktop" ];
        })

        # Wine
        (lib.mkIf cfg.wine {
          "application/x-ms-dos-executable" = [ "wine.desktop" ];
          "application/x-msdownload" = [ "wine.desktop" ];
          "application/x-msi" = [ "wine.desktop" ];
        })
      ];
    };

    home.sessionVariables = lib.mkIf cfg.browser {
      BROWSER = "firefox.desktop";
    };
  };
}
