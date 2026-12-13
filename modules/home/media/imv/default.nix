{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.home.imv;
in
{
  options.my.home.imv = {
    enable = lib.mkEnableOption "imv";
  };

  config = lib.mkIf cfg.enable {
    home.packages = [
      pkgs.imv
    ];

    xdg.configFile."imv/config".text = ''
      [binds]
      <Delete> = exec trash "$imv_current_file"; next
      e = exec sh -c 'dir=$(dirname "$1") && base=$(basename "$1") && name="''${base%.*}" && name="''${name%_edit[0-9]*}" && for i in $(seq 1 999); do [ ! -e "$dir/''${name}_edit$i.png" ] && exec satty -f "$1" --output-filename "$dir/''${name}_edit$i.png"; done' _ "$imv_current_file"
    '';
  };
}
