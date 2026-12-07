{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.home.lint;

  hadolint-bin = pkgs.stdenv.mkDerivation {
    pname = "hadolint";
    version = "2.15.1";

    src = pkgs.fetchurl {
      url = "https://github.com/hadolint/hadolint/releases/download/v2.15.1/hadolint-linux-x86_64";
      sha256 = "c7187db94eeeeca956519a6af171adc31453941a1e777961f6e680f697c8c507";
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
