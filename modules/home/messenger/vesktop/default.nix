{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.home.vesktop;

  vesktopWrapped = pkgs.symlinkJoin {
    name = "vesktop-wayland";
    paths = [ pkgs.vesktop ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      wrapProgram $out/bin/vesktop \
        --add-flags "--disable-gpu-memory-buffer-video-frames"
    '';
  };
in
{
  options.my.home.vesktop = {
    enable = lib.mkEnableOption "vesktop";
  };

  config = lib.mkIf cfg.enable {
    home.packages = [
      vesktopWrapped
    ];
  };
}
