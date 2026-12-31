{ ... }:
{
  imports = [
    # App
    ./app/docker
    ./app/nautilus
    ./app/podman
    ./app/steam
    ./app/virt-manager
    ./app/wine

    # Core
    ./core/boot
    ./core/kernel
    ./core/locale
    ./core/nix
    ./core/oomd
    ./core/package
    ./core/swap
    ./core/zsh

    # Desktop
    ./desktop/codec
    ./desktop/environment
    ./desktop/fonts
    ./desktop/getty
    ./desktop/jovian
    ./desktop/niri
    ./desktop/stylix
    ./desktop/umbriel
    ./desktop/uwsm

    # Hardware
    ./hardware/bluetooth
    ./hardware/cpu
    ./hardware/gpu
    ./hardware/logind
    ./hardware/pipewire
    ./hardware/pipewire-jack
    ./hardware/power
    ./hardware/wireplumber-disable-hdmi-dp

    # Network
    ./network/fail2ban
    ./network/network
    ./network/openssh
    ./network/tailscale
    ./network/zapret
    ./network/zapret-discord-youtube
    ./network/zapret2

    # Security
    ./security/hyprlock
    ./security/sops

    # Service
    ./service/docker-container/tg-ws-proxy
    ./service/polkit-gnome
    ./service/restic
    ./service/sunshine
    ./service/sunshine-stream

    # User
    ./user
  ];
}
