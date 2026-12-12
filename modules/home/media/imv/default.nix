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
      e = exec sh -c 'dir=$(dirname "$1"); base=$(basename "$1"); name="''${base%.*}"; name="''${name%_edit[0-9]*}"; i=1; while [ -e "$dir/''${name}_edit$i.png" ]; do i=$((i+1)); done; satty -f "$1" --output-filename "$dir/''${name}_edit$i.png"' _ "$imv_current_file"
    '';
  };
}
