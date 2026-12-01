{
  config,
  lib,
  ...
}:
let
  cfg = config.my.home.fuzzel;
  colors = config.lib.stylix.colors;
in
{
  options.my.home.fuzzel = {
    enable = lib.mkEnableOption "fuzzel";
  };

  config = lib.mkIf cfg.enable {
    programs.fuzzel = {
      enable = true;

      settings = {
        main = {
          lines = 15;
          width = 25;
          prompt = "#>";
          terminal = "kitty -e";
          icons-enabled = false;
          dpi-aware = "auto";
        };

        border = {
          radius = 2;
          width = 2;
        };

        colors = {
          border = lib.mkForce "${colors.base0E}ff";
          selection = lib.mkForce "${colors.base0E}33";
          match = lib.mkForce "${colors.base04}ff";
          selection-text = lib.mkForce "${colors.base04}ff";
          selection-match = lib.mkForce "${colors.base05}ff";
        };
      };
    };
  };
}
