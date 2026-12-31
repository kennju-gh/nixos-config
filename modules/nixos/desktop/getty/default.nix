{
  username,
  config,
  lib,
  ...
}:
let
  cfg = config.my.system.getty;
in
{
  options.my.system.getty = {
    enable = lib.mkEnableOption "getty";

    autologin = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Automatically log in user on tty1 without password";
    };

    session = lib.mkOption {
      type = lib.types.str;
      default = "niri.desktop";
      description = "Desktop session file started via uwsm on login";
    };
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = config.my.system.uwsm.enable;
        message = "my.system.getty requires my.system.uwsm.enable = true";
      }
      {
        assertion = cfg.session != "";
        message = "my.system.getty.session must not be empty";
      }
    ];

    services.getty.autologinUser = lib.mkIf cfg.autologin username;

    environment.loginShellInit = ''
      if uwsm check may-start; then
        exec uwsm start ${lib.escapeShellArg cfg.session}
      fi
    '';
  };
}
