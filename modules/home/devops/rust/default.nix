{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.home.rust;
in
{
  options.my.home.rust = {
    enable = lib.mkEnableOption "rust";
  };

  config = lib.mkIf cfg.enable {
    home.packages = [
      pkgs.rustc
      pkgs.cargo
      pkgs.rustfmt
      pkgs.clippy
      pkgs.rust-analyzer
      pkgs.rustPlatform.rustLibSrc
    ];

    home.sessionVariables = {
      RUST_SRC_PATH = "${pkgs.rustPlatform.rustLibSrc}";
    };
  };
}
