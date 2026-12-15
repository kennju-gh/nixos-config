{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.home.calcurse;
  parentDir = dirOf cfg.dataDir;

  /*
    calcurseConf = pkgs.writeText "calcurse.conf" ''
      appearance.calendarview=monthly
      appearance.compactpanels=no
      appearance.defaultpanel=calendar
      appearance.headerline=yes
      appearance.notifybar=yes
      appearance.todoview=show-completed
      format.inputdate=1
      format.notifydate=%a %d.%m.%Y
      format.notifytime=%H:%M
      format.outputdate=%d.%m.%Y
      general.autogc=no
      general.autosave=yes
      general.confirmdelete=yes
      general.confirmquit=no
      general.firstdayofweek=monday
      general.multipledays=yes
      general.periodicsave=0
      general.systemevents=yes
      notification.command=notify-send -a "Calendar" "Calendar" "%s"
      notification.notifyall=no
      notification.warning=300
    '';
  */

  calcurseWrapped = pkgs.symlinkJoin {
    name = "calcurse-wrapped";
    paths = [ pkgs.calcurse ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      wrapProgram $out/bin/calcurse \
        --run 'if [ ! -d ${lib.escapeShellArg parentDir} ]; then notify-send -u normal "Calendar" "Parent directory ${parentDir} does not exist yet."; exit 1; fi' \
        --add-flags "-D ${lib.escapeShellArg cfg.dataDir}"
    '';
  };
in
{
  options.my.home.calcurse = {
    enable = lib.mkEnableOption "calcurse";

    dataDir = lib.mkOption {
      type = lib.types.str;
      default = "${config.home.homeDirectory}/.local/share/calcurse";
      description = "Directory where calcurse stores its data";
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = [
      calcurseWrapped
    ];

    systemd.user.services.calcurse-daemon = {
      Unit = {
        Description = "Calcurse background notification daemon";
        After = [ "graphical-session.target" ];
        ConditionPathExists = parentDir;
      };
      Service = {
        Type = "forking";
        ExecStart = "${calcurseWrapped}/bin/calcurse --daemon";
        ExecStop = "${calcurseWrapped}/bin/calcurse --quit";
        Restart = "on-failure";
      };
      Install = {
        WantedBy = [ "graphical-session.target" ];
      };
    };
  };
}
