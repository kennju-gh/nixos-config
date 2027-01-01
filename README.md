# NixOS Configuration

A personal, highly modular, and declarative NixOS configuration using **Flakes**, **Home Manager**, and **Stylix**. This setup is designed for a seamless Wayland desktop experience (powered by **Umbriel**, with **Niri** available as a fallback) with a focus on DevOps workflows, gaming, and audio production.

## Screenshots

![Desktop](./screenshots/desktop.png)
*Desktop + Waybar*

![Terminal](./screenshots/terminal.png)
*Umbriel + Kitty*

![Wlogout](./screenshots/wlogout.png)
*Wlogout*

## Hosts

The configuration manages three machine profiles via the `lib/mkHost.nix` factory:

*   **`desktop`**: The primary desktop workstation.
    *   *Features*: Full work and gaming setup, audio production (Carla, Reaper, Yabridge), and heavy DevOps tooling. Runs **Umbriel** as the main compositor (currently configured via a boot `specialisation`, with **Niri** kept as a fallback session).
*   **`laptop`** *(Planned)*: A lightweight laptop setup.
    *   *Features*: Core essentials, excluding heavy desktop-specific modules.
*   **`console`** *(Planned)*: A dedicated living room console build.
    *   *Features*: Built on **Jovian-NixOS** for a SteamOS-like experience. Boots directly into Steam Gaming Mode with Gamescope and Decky Loader, with Niri as a desktop fallback.

## Repository Structure

The repository follows a strict separation of concerns between system-level (NixOS) and user-level (Home Manager) configurations, where every module is controlled via `my.system.*` or `my.home.*` options.

### Core Structure
*   `flake.nix`: The entry point. Defines inputs (`nixpkgs` on `unstable`, `nixpkgs-stable` fallback, `disko`, `home-manager`, `stylix`, `sops-nix`, `umbriel`, `luciole`, `zapret-discord-youtube`, `jovian`), outputs, and `nixfmt` formatter.
*   `lib/mkHost.nix`: A custom factory function to generate host configurations, passing down `inputs`, `username`, `disks`, and `hostName` via `specialArgs`.
*   `hosts/`: Host-specific configurations (`desktop`, `laptop`, `console`, and shared `common/` mounts).
*   `modules/disko/`: Declarative Btrfs subvolume layout (`btrfs-layout.nix`).
*   `overlays/`: Custom overlays (`stable.nix` to provide packages from `nixpkgs-stable` on the unstable system).
*   `screenshots/`: Images used in this README.
*   `secrets/`: Encrypted secrets (`secrets.yaml`) managed by `sops-nix`.

### NixOS Modules (`modules/nixos/`)
*   **`app/`**: System-wide applications (`docker`, `luciole`, `podman`, `steam`, `virt-manager`, `wine`).
*   **`core/`**: Base system configuration (`boot`, `kernel`, `locale`, `nix`, `oomd`, `package`, `swap`, `zsh`).
*   **`desktop/`**: Desktop environment and compositor setup (`codec`, `environment`, `fonts`, `getty`, `jovian`, `niri`, `stylix`, `umbriel`, `uwsm`).
*   **`hardware/`**: Hardware-specific tweaks (`bluetooth`, `cpu`, `gpu`, `logind`, `pipewire`, `pipewire-jack`, `power`, `wireplumber-disable-hdmi-dp`).
*   **`network/`**: Networking, firewall, and DPI circumvention (`fail2ban`, `network`, `openssh`, `tailscale`, `zapret`, `zapret-discord-youtube`, `zapret2`).
*   **`security/`**: System security and secret management (`hyprlock`, `sops`).
*   **`service/`**: Background services, containers, and daemons (`docker-container/tg-ws-proxy`, `polkit-gnome`, `restic`, `sunshine`, `sunshine-stream`).
*   **`user/`**: User account definition and Home Manager integration.

### Home Manager Modules (`modules/home/`)
*   **`backup/`**: Backup and sync utilities (`rsync`, `rsync-backup`).
*   **`browser/`**: Web browsers (`firefox`).
*   **`cli/`**: Command-line tools (`btop`, `calcurse`, `diskwatch`, `fastfetch`, `neovim`, `nvtop`, `yazi`).
*   **`desktop/`**: User-level desktop apps and configs (`fuzzel`, `gtk`, `hypridle`, `hyprlock`, `luciole`, `mako`, `niri`, `qt`, `swaybg`, `tomat`, `umbriel`, `waybar`, `wl-clip-persist`, `wlogout`, `wlsunset`).
*   **`device/`**: Device-specific tools (`ios`).
*   **`devops/`**: DevOps and development tooling (`ansible`, `gh`, `git`, `glab`, `go`, `json-yaml`, `just`, `kubernetes`, `lazydocker`, `lazygit`, `lint`, `mosh`, `python`, `rust`, `terraform`, `trivy`, `vscode`).
*   **`document/`**: Document viewers and editors (`libreoffice-qt`, `obsidian`, `qalculate-gtk`, `zathura`).
*   **`gaming/`**: Gaming tools (`mangohud`, `obs-studio`, `pince`, `qbittorrent`).
*   **`guitar/`**: Audio production (`carla`, `reaper`, `yabridge`).
*   **`media/`**: Media players and tools (`coppwr`, `foliate`, `imv`, `kid3-qt`, `mpd`, `mpv`, `rmpc`, `satty`, `spectral-mic`).
*   **`messenger/`**: Communication apps (`telegram-desktop`, `webcord`).
*   **`security/`**: User-level security (`gpg`, `keepassxc`).
*   **`service/`**: User-level background services (`usque`).
*   **`shell/`**: Shell environment (`direnv`, `fzf`, `kitty`, `starship`, `tmux`, `zoxide`, `zsh`).
*   **`system/`**: XDG directories and mime-types (`xdg-dir`, `xdg-mime`).

## Just

This configuration uses a `justfile` to simplify common tasks.

```bash
# Update flake inputs, build for next boot, and push to Git.
just update

# Build the configuration for the next boot.
just boot

# Apply the configuration immediately.
just switch

# Run garbage collection (keeps 3 generations).
just gc

# Check flake eval.
just check
```
