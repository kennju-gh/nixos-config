{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.system.virt-manager;
in
{
  options.my.system.virt-manager = {
    enable = lib.mkEnableOption "virt-manager";
  };

  config = lib.mkIf cfg.enable {
    virtualisation.libvirtd = {
      enable = true;

      qemu = {
        swtpm.enable = true;
      };
    };

    virtualisation.spiceUSBRedirection.enable = true;
    programs.virt-manager.enable = true;

    environment.systemPackages = [
      pkgs.spice-gtk
    ];

    security.wrappers.spice-client-glib-usb-acl-helper.source = "${pkgs.spice-gtk}/bin/spice-client-glib-usb-acl-helper";

    networking.firewall.trustedInterfaces = [ "virbr0" ];

    fileSystems."/var/lib/libvirt/images" = {
      device = "/.vm";
      fsType = "none";
      options = [
        "bind"
        "noatime"
        "x-systemd.requires-mounts-for=/.vm"
        "x-systemd.requires-mounts-for=/var/lib/libvirt"
      ];
    };

    systemd.tmpfiles.rules = [
      "d /var/lib/libvirt 0755 root root - -"
      "d /var/lib/libvirt/images 0755 root root - -"
      "d /.vm 0755 root libvirtd - -"
      "h /.vm - - - - +C"
    ];

    systemd.services.libvirtd = {
      unitConfig.RequiresMountsFor = [
        "/.vm"
        "/var/lib/libvirt/images"
      ];
      after = [ "systemd-tmpfiles-setup.service" ];
      requires = [ "systemd-tmpfiles-setup.service" ];
    };
  };
}
