{
  config,
  lib,
  ...
}:
let
  cfg = config.my.home.mako;
  colors = config.lib.stylix.colors.withHashtag;
in
{
  options.my.home.mako = {
    enable = lib.mkEnableOption "mako";
  };

  config = lib.mkIf cfg.enable {
    services.mako = {
      enable = true;

      settings = {
        actions = true;
        anchor = "top-right";
        default-timeout = 5000;
        width = 300;
        height = 200;
        margin = 10;
        padding = 8;
        border-size = 2;
        border-radius = 2;
        border-color = lib.mkForce colors.base0E;
        icons = true;
        markup = true;
        layer = "top";
        group-by = "app-name";
        on-button-left = "invoke-default-action";
        on-button-right = "dismiss";

        "app-name=Calendar" = {
          default-timeout = 0;
          ignore-timeout = true;
          group-by = "none";
          border-color = lib.mkForce colors.base0D;
        };
      };
    };
  };
}
