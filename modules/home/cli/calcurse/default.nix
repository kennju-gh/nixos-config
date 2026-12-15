{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.home.calcurse;
  parentDir = dirOf cfg.dataDir;

  calcurseConf = pkgs.writeText "conf" ''
    appearance.calendarview=monthly
    appearance.compactpanels=yes
    appearance.defaultpanel=calendar
    appearance.layout=5
    appearance.headerline=yes
    appearance.eventseparator=yes
    appearance.dayseparator=yes
    appearance.emptyline=yes
    appearance.emptyday=--
    appearance.notifybar=yes
    appearance.sidebarwidth=0
    appearance.theme=magenta on default
    appearance.todoview=hide-completed
    appearance.headingpos=right-justified
    daemon.enable=yes
    daemon.log=no
    format.inputdate=2
    format.notifydate=%a %d.%m.%Y
    format.notifytime=%H:%M
    format.appointmenttime=%H:%M
    format.outputdate=%d.%m.%Y
    format.dayheading=%B %e, %Y
    general.autogc=no
    general.autosave=yes
    general.confirmdelete=yes
    general.confirmquit=no
    general.firstdayofweek=monday
    general.multipledays=yes
    general.periodicsave=0
    general.systemevents=yes
    notification.command=sh -c 'TEXT=$(calcurse --next | tail -n +2 | xargs); ACTION=$(notify-send -a "Calendar" --action="default=Open" "Calendar" "$TEXT"); [ "$ACTION" = "default" ] && kitty --app-id floating-calcurse -e calcurse' &
    notification.notifyall=flagged-only
    notification.warning=60
  '';

  calcurseWrapped = pkgs.symlinkJoin {
    name = "calcurse-wrapped";
    paths = [ pkgs.calcurse ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      wrapProgram $out/bin/calcurse \
        --run 'if [ ! -d ${lib.escapeShellArg parentDir} ]; then notify-send -u normal "Calendar" "Parent directory ${parentDir} does not exist yet."; exit 1; fi; mkdir -p ${lib.escapeShellArg cfg.dataDir}; ln -sf ${calcurseConf} ${lib.escapeShellArg "${cfg.dataDir}/conf"}' \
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
        Description = "Start calcurse background daemon on login";
        After = [ "graphical-session.target" ];
        ConditionPathExists = parentDir;
      };
      Service = {
        Type = "forking";
        Environment = "PATH=/run/current-system/sw/bin:${config.home.profileDirectory}/bin";
        ExecStart = "${calcurseWrapped}/bin/calcurse --daemon";
        Restart = "no";
      };
      Install = {
        WantedBy = [ "graphical-session.target" ];
      };
    };
  };
}
