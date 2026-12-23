{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.home.rsync-backup;

  rsyncBackupScript = pkgs.writeShellApplication {
    name = "rsync-backup";
    runtimeInputs = [
      pkgs.rsync
      pkgs.udisks2
      pkgs.util-linux
      pkgs.coreutils
      pkgs.gawk
    ];
    text = ''
      set -euo pipefail

      LABEL=${lib.escapeShellArg cfg.diskLabel}
      DEST_SUBDIR=${lib.escapeShellArg cfg.destSubdir}
      SRC_OBSIDIAN="${config.home.homeDirectory}/Documents/IDDQD"
      SRC_KEEPASS="${config.home.homeDirectory}/Documents/IDKFA"

      for src in "$SRC_OBSIDIAN" "$SRC_KEEPASS"; do
        if [ ! -d "$src" ] || [ -z "$(ls -A "$src")" ]; then
          echo "Error: Source directory '$src' is missing or empty. Aborting." >&2
          exit 1
        fi
      done

      DEVICES=$(lsblk -lnpo NAME,LABEL | awk -v label="$LABEL" '$2 == label {print $1}')

      if [ -z "$DEVICES" ]; then
        echo "Error: Block device with label '$LABEL' not found." >&2
        exit 1
      fi

      DEVICE_COUNT=$(printf '%s\n' "$DEVICES" | wc -l)
      if [ "$DEVICE_COUNT" -gt 1 ]; then
        echo "Error: Multiple devices found with label '$LABEL':" >&2
        echo "$DEVICES" >&2
        exit 1
      fi

      DEVICE="$DEVICES"
      MOUNT_POINT=$(findmnt -n -o TARGET "$DEVICE" 2>/dev/null || true)
      WAS_MOUNTED=true

      cleanup() {
        local exit_code=$?
        cd /
        if [ "$WAS_MOUNTED" = false ] && [ -n "$MOUNT_POINT" ] && mountpoint -q "$MOUNT_POINT"; then
          echo "Flushing filesystem buffers..."
          sync
          echo "Unmounting $DEVICE from $MOUNT_POINT..."
          udisksctl unmount -b "$DEVICE" || echo "Warning: Failed to unmount $DEVICE" >&2
        fi
        exit "$exit_code"
      }
      trap cleanup EXIT

      if [ -z "$MOUNT_POINT" ]; then
        WAS_MOUNTED=false
        echo "Mounting $DEVICE (label: $LABEL)..."
        udisksctl mount -b "$DEVICE"
        MOUNT_POINT=$(findmnt -n -o TARGET "$DEVICE" 2>/dev/null || true)
      fi

      if [ -z "$MOUNT_POINT" ] || ! mountpoint -q "$MOUNT_POINT"; then
        echo "Error: Failed to verify mountpoint for $DEVICE." >&2
        exit 1
      fi

      DEST="''${MOUNT_POINT}/''${DEST_SUBDIR}"
      HISTORY_DIR="''${DEST}/_history/$(date +%d-%m-%Y_%H-%M-%S)"
      mkdir -p "$DEST"

      echo "Backing up IDDQD (Obsidian) and IDKFA (KeePass) to ''${DEST}..."
      rsync -rltis --checksum --delete \
        --backup --backup-dir="$HISTORY_DIR" \
        --exclude='/_history' \
        --exclude='.git' \
        --exclude='.gitignore' \
        --exclude='.trash' \
        "$SRC_OBSIDIAN" \
        "$SRC_KEEPASS" \
        "$DEST/"

      if [ ! -d "''${DEST}/IDDQD" ] || [ ! -d "''${DEST}/IDKFA" ]; then
        echo "Error: Backup verification failed — target directories missing in ''${DEST}." >&2
        exit 1
      fi

      echo "Backup verified and completed successfully."
    '';
  };
in
{
  options.my.home.rsync-backup = {
    enable = lib.mkEnableOption "rsync-backup";

    diskLabel = lib.mkOption {
      type = lib.types.str;
      example = "ARCHIVE";
      description = "Filesystem label of the target backup partition";
    };

    destSubdir = lib.mkOption {
      type = lib.types.str;
      example = "Backup";
      description = "Destination subdirectory relative to the partition mountpoint";
    };
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = cfg.diskLabel != "";
        message = "my.home.rsync-backup.diskLabel must not be empty.";
      }
      {
        assertion = cfg.destSubdir != "";
        message = "my.home.rsync-backup.destSubdir must not be empty.";
      }
      {
        assertion = config.my.home.obsidian.enable;
        message = "my.home.rsync-backup requires my.home.obsidian to be enabled.";
      }
      {
        assertion = config.my.home.keepassxc.enable;
        message = "my.home.rsync-backup requires my.home.keepassxc to be enabled.";
      }
    ];

    home.packages = [
      rsyncBackupScript
    ];

    systemd.user.services.rsync-backup = {
      Unit = {
        Description = "Manual backup of Obsidian and KeePass to external NTFS HDD";
        After = [ "graphical-session.target" ];
      };
      Service = {
        Type = "oneshot";
        PassEnvironment = [
          "DISPLAY"
          "WAYLAND_DISPLAY"
          "XDG_RUNTIME_DIR"
        ];
        ExecStart = "${rsyncBackupScript}/bin/rsync-backup";
      };
    };
  };
}
