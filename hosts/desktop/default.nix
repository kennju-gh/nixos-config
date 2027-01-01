{
  username,
  pkgs,
  lib,
  ...
}:
{
  imports = [
    ./hardware.nix
    ../common/filesystems.nix
    ../../modules/disko/btrfs-layout.nix
  ];

  config = {

    # == User modules (Home Manager)
    # -- Enable user-level features here:

    home-manager.users.${username} = {

      # Backup
      my.home.rsync.enable = true;
      my.home.rsync-backup = {
        enable = true;
        diskLabel = "ARCHIVE";
        destSubdir = "Backup";
      };

      # Browser
      my.home.firefox.enable = true;

      # CLI
      my.home.btop.enable = true;
      my.home.calcurse.enable = true;
      my.home.diskwatch.enable = true;
      my.home.fastfetch.enable = true;
      my.home.neovim.enable = true;
      my.home.nvtop.enable = true;
      my.home.yazi.enable = true;

      # Desktop
      my.home.fuzzel.enable = true;
      my.home.gtk.enable = true;
      my.home.hypridle = {
        enable = true;
        lockScreen = false; # temporarily disabled
        timeouts = {
          lock = 180;
          monitorOff = 200;
          suspend = 420;
        };
      };
      my.home.hyprlock.enable = true;
      my.home.mako.enable = true;
      my.home.nautilus-dconf.enable = true;
      my.home.niri = {
        enable = false; # disabled
        profile = "desktop";
      };
      my.home.qt.enable = true;
      my.home.swaybg.enable = true;
      my.home.tomat.enable = true;
      my.home.umbriel = {
        enable = true;
        profile = "desktop";
      };
      my.home.waybar = {
        enable = true;
        output = "HDMI-A-1";
        hwmon = {
          cpu = "/sys/devices/platform/coretemp.0/hwmon/hwmon3/temp1_input";
          gpu = "/sys/devices/pci0000:00/0000:00:01.0/0000:01:00.0/0000:02:00.0/0000:03:00.0/hwmon/hwmon2/temp1_input";
        };
      };
      my.home.wl-clip-persist.enable = true;
      my.home.wlogout.enable = true;
      my.home.wlsunset = {
        enable = true;
        sunrise = "07:00";
        sunset = "20:00";
        dayTemp = 6500;
        nightTemp = 4000;
        duration = 10;
      };

      # Device
      my.home.ios.enable = true;

      # DevOps
      my.home.ansible.enable = true;
      my.home.gh.enable = true;
      my.home.git.enable = true;
      my.home.glab.enable = true;
      my.home.go.enable = true;
      my.home.json-yaml.enable = true;
      my.home.just.enable = true;
      my.home.kubernetes.enable = true;
      my.home.lazydocker.enable = true;
      my.home.lazygit.enable = true;
      my.home.lint.enable = true;
      my.home.mosh.enable = true;
      my.home.python.enable = true;
      my.home.rust.enable = true;
      my.home.terraform.enable = true;
      my.home.trivy.enable = true;
      my.home.vscode.enable = true;

      # Document
      my.home.libreoffice-qt.enable = false; # temporarily disabled
      my.home.obsidian.enable = true;
      my.home.qalculate-gtk.enable = true;
      my.home.zathura.enable = true;

      # Gaming
      my.home.mangohud.enable = true;
      my.home.obs-studio.enable = false; # temporarily disabled
      my.home.pince.enable = true;
      my.home.qbittorrent.enable = true;

      # Guitar
      my.home.carla.enable = true;
      my.home.reaper.enable = true;
      my.home.yabridge.enable = true;

      # Media
      my.home.coppwr.enable = true;
      my.home.foliate.enable = true;
      my.home.imv.enable = true;
      my.home.kid3-qt.enable = true;
      my.home.mpd.enable = true;
      my.home.mpv.enable = true;
      my.home.rmpc.enable = true;
      my.home.satty.enable = true;
      my.home.spectral-mic.enable = true;

      # Messenger
      my.home.telegram-desktop.enable = true;
      my.home.webcord.enable = true;

      # Security
      my.home.gpg.enable = true;
      my.home.keepassxc.enable = true;

      # Service
      my.home.usque = {
        enable = true;
        mode = "socks";
        bindAddress = "127.17.0.3";
        port = 1444;
        http2 = true;
        insecure = true;
      };

      # Shell
      my.home.direnv.enable = true;
      my.home.fzf.enable = true;
      my.home.kitty.enable = true;
      my.home.starship.enable = true;
      my.home.tmux.enable = true;
      my.home.zoxide.enable = true;
      my.home.zsh.enable = true;

      # System
      my.home.xdg-dir.enable = true;
      my.home.xdg-mime = {
        enable = true;
        book = true;
        browser = true;
        dev = true;
        file-manager = true;
        media = true;
        office = false; # temporarily disabled
        pdf = true;
        wine = true;
      };
    };

    # == System modules (NixOS)
    # -- Enable system-level features here:

    # App
    my.system.docker.enable = true;
    my.system.nautilus.enable = true;
    my.system.podman.enable = true;
    my.system.steam.enable = true;
    my.system.virt-manager.enable = true;
    my.system.wine.enable = true;

    # Core
    my.system.boot = {
      enable = true;
      configurationLimit = 3;
      plymouth = false; # disabled
    };
    my.system.kernel = {
      enable = true;
      packages = pkgs.linuxPackages_latest;
      params = [
        # amdgpu params are kept commented for debugging reference
        # "amdgpu.dcdebugmask=0x410"
        # "amdgpu.no_vpe_idle_pg=1"
        # "amdgpu.runpm=0"
        "amdgpu.gpu_recovery=1" # reset GPU after a hang instead of requiring reboot
        "video=HDMI-A-1:2560x1440@120"
        "video=DP-2:1920x1080@60"
      ];
    };
    my.system.locale = {
      enable = true;
      timeZone = "Europe/Moscow";
      defaultLocale = "en_US.UTF-8";
      keyMap = "us";
    };
    my.system.nix = {
      enable = true;
      stateVersion = "26.05"; # set to current release at initial install
    };
    my.system.oomd.enable = true;
    my.system.package.enable = true;
    my.system.swap.enable = true;
    my.system.zsh.enable = true;

    # Desktop
    my.system.codec.enable = true;
    my.system.environment.enable = true;
    my.system.fonts.enable = true;
    my.system.getty = {
      enable = true;
      autologin = true;
      session = "umbriel.desktop";
    };
    my.system.jovian.enable = false; # disabled
    my.system.niri.enable = false; # disabled
    my.system.stylix.enable = true;
    my.system.umbriel.enable = true;
    my.system.uwsm.enable = true;

    # Hardware
    my.system.bluetooth = {
      enable = true;
      fastConnectable = false; # temporarily disabled
    };
    my.system.cpu = {
      enable = true;
      vendor = "intel";
    };
    my.system.gpu = {
      enable = true;
      vendor = "amd";
      overdrive = true;
    };
    my.system.logind.enable = false; # disabled
    my.system.pipewire = {
      enable = true;
      minQuantum = 256;
      maxQuantum = 2048;
    };
    my.system.pipewire-jack = {
      enable = true;
      quantum = 256;
      rate = 48000;
    };
    my.system.power = {
      enable = true;
      upower = true;
      powerProfiles = false; # disabled
    };
    my.system.wireplumber-disable-hdmi-dp = {
      enable = true;
      devices = [ "alsa_card.pci-0000_03_00.1" ]; # (wpctl status)
    };

    # Network
    my.system.fail2ban.enable = true;
    my.system.network = {
      enable = true;
      hostName = "nixos";
    };
    my.system.openssh = {
      enable = true;
      port = 62419;
      passwordAuthentication = false; # disabled
    };
    my.system.tailscale.enable = false; # temporarily disabled
    my.system.zapret.enable = false; # disabled
    my.system.zapret-discord-youtube.enable = true;
    my.system.zapret2.enable = false; # disabled

    # Security
    my.system.hyprlock.enable = true;
    my.system.sops.enable = true;

    # Service
    my.system.tg-ws-proxy.enable = true;
    my.system.polkit-gnome.enable = true;
    my.system.restic.enable = true;
    my.system.sunshine.enable = false; # temporarily disabled
    my.system.sunshine-stream.enable = false; # temporarily disabled

    # User
    my.system.user = {
      enable = true;
      extraGroups = [
        "wheel"
        "networkmanager"
        "docker"
        "libvirtd"
        "kvm"
        "i2c"
        "audio"
        "realtime"
        "video"
      ];
      stateVersion = "26.05"; # set to current release at initial install
    };

    # == Specialisations
    specialisation.niri.configuration = {
      system.nixos.tags = [ "niri" ];

      my.system.umbriel.enable = lib.mkForce false; # disabled
      my.system.niri.enable = lib.mkForce true;
      my.system.getty.session = lib.mkForce "niri.desktop";

      home-manager.users.${username} = {
        my.home.umbriel.enable = lib.mkForce false; # disabled
        my.home.niri = {
          enable = lib.mkForce true;
          profile = "desktop";
        };
      };
    };
  };
}
