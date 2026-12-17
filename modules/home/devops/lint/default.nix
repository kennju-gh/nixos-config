{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.home.lint;

  # hadolint in nixpkgs is broken and unmaintained; using upstream binary.
  # Replace with pkgs.hadolint when nixpkgs fixes it.
  hadolint-bin = pkgs.stdenv.mkDerivation {
    pname = "hadolint";
    version = "2.16.1";

    src = pkgs.fetchurl {
      url = "https://github.com/hadolint/hadolint/releases/download/v2.16.1/hadolint-linux-x86_64";
      hash = "sha256:a61d39d96e6567f80066a978f37374116392ebae7024f1e09130eb1c96402244";
    };

    dontUnpack = true;
    nativeBuildInputs = [ pkgs.autoPatchelfHook ];
    buildInputs = [
      pkgs.gmp
      pkgs.libffi
      pkgs.ncurses
    ];

    installPhase = ''
      mkdir -p $out/bin
      cp $src $out/bin/hadolint
      chmod +x $out/bin/hadolint
    '';
  };
in
{
  options.my.home.lint = {
    enable = lib.mkEnableOption "lint";
  };

  config = lib.mkIf cfg.enable {
    home.packages = [
      pkgs.yamllint
      pkgs.shellcheck
      pkgs.shfmt
      hadolint-bin
      pkgs.actionlint
      pkgs.nix-output-monitor
      pkgs.nixfmt
      pkgs.nixd
      pkgs.statix
      pkgs.deadnix
    ];
  };
}
