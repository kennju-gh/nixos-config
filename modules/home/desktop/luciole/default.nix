{
  osConfig,
  inputs,
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.home.luciole;
  colors = config.lib.stylix.colors.withHashtag;
  toml = pkgs.formats.toml { };
  luciolePkg = inputs.luciole.packages.${pkgs.stdenv.hostPlatform.system}.default;

  palette = {
    primary = colors.base0E;
    on_primary = colors.base00;
    primary_container = colors.base02;
    on_primary_container = colors.base05;

    secondary = colors.base0A;
    on_secondary = colors.base00;
    secondary_container = colors.base02;
    on_secondary_container = colors.base05;

    tertiary = colors.base0C;
    on_tertiary = colors.base00;
    tertiary_container = colors.base02;
    on_tertiary_container = colors.base05;

    error = colors.base0F;
    on_error = colors.base00;
    error_container = colors.base01;
    on_error_container = colors.base0F;

    surface = colors.base00;
    surface_container_low = colors.base01;
    surface_container = colors.base01;
    surface_container_high = colors.base02;
    surface_container_highest = colors.base03;
    on_surface = colors.base05;
    on_surface_variant = colors.base04;

    outline_variant = colors.base03;
    hover = colors.base02;
    on_hover = colors.base05;
    shadow = colors.base00;
    scrim = colors.base00;
  };
in
{
  imports = [
    inputs.luciole.homeModules.default
  ];

  options.my.home.luciole = {
    enable = lib.mkEnableOption "luciole";
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = osConfig.my.system.luciole.enable;
        message = "my.home.luciole requires my.system.luciole.enable = true";
      }
    ];

    programs.luciole = {
      enable = true;
      package = luciolePkg;
      settings = {
        schema_version = 1;
        browser = {
          color_scheme = "auto";
        };
      };
    };

    xdg.configFile."luciole/colors.toml" = lib.mkIf osConfig.my.system.stylix.enable {
      source = toml.generate "luciole-colors.toml" {
        colors = palette;
        dark = palette;
        light = palette;
      };
    };
  };
}
