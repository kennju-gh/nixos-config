{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.home.imv;

  imvEditScript = pkgs.writeShellScript "imv-edit" ''
    file="$1"
    dir=$(dirname "$file")
    base=$(basename "$file")
    name="''${base%.*}"
    name="''${name%_edit[0-9]*}"

    i=1
    while [ -e "$dir/''${name}_edit$i.png" ]; do
      i=$((i + 1))
    done

    ${lib.getExe pkgs.satty} -f "$file" --output-filename "$dir/''${name}_edit$i.png" >/dev/null 2>&1 &
  '';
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
      e = exec ${imvEditScript} "$imv_current_file"
    '';
  };
}
