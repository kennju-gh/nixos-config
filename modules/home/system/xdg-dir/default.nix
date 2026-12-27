{
  config,
  lib,
  ...
}:
let
  cfg = config.my.home.xdg-dir;
in
{
  options.my.home.xdg-dir = {
    enable = lib.mkEnableOption "xdg-dir";
  };

  config = lib.mkIf cfg.enable {
    xdg.userDirs = {
      enable = true;
      createDirectories = true;

      desktop = "$HOME/Desktop";
      documents = "$HOME/Document";
      download = "$HOME/Download";
      music = "$HOME/Music";
      pictures = "$HOME/Picture";
      projects = "$HOME/Project";
      publicShare = "$HOME/Public";
      templates = "$HOME/Template";
      videos = "$HOME/Video";
    };
  };
}
