{
  config,
  lib,
  ...
}:
let
  cfg = config.my.home.zsh;
  colors = config.lib.stylix.colors.withHashtag;
in
{
  options.my.home.zsh = {
    enable = lib.mkEnableOption "zsh";
  };

  config = lib.mkIf cfg.enable {
    programs.zsh = {
      enable = true;
      enableCompletion = true;
      autosuggestion = {
        enable = true;
        highlight = "fg=${colors.base04}";
      };
      syntaxHighlighting.enable = true;

      history = {
        size = 10000;
        path = "$HOME/.zsh_history";
        ignoreDups = true;
        share = true;
      };
    };
  };
}
