{ ... }:
{
  fileSystems."/mnt/DATA" = {
    device = "/dev/disk/by-label/DATA";
    fsType = "xfs";
    options = [
      "noatime"
      "nofail"
      "x-systemd.device-timeout=5s"
    ];
  };
}
