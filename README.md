# NixOS Configuration

A personal, highly modular, and declarative NixOS configuration using **Flakes**, **Home Manager**, and **Stylix**. This setup is designed for a seamless desktop experience with a focus on DevOps workflows, gaming, audio production, and game streaming.

## Screenshots

![Desktop](./screenshots/desktop.png)
*Desktop + Waybar*

![Terminal](./screenshots/terminal.png)
*Niri + Kitty*

![Wlogout](./screenshots/wlogout.png)
*Wlogout*

## Hosts

The configuration manages three machine profiles via the `lib/mkHost.nix` factory:

*   **`desktop`**: The primary desktop workstation.
    *   *Features*: Full work and gaming setup, streaming (OBS, Sunshine), audio production (Carla, Reaper, Yabridge), and heavy DevOps tooling.
*   **`laptop`** *(Planned)*: A lightweight laptop setup.
    *   *Features*: Core essentials, but excludes heavy desktop-specific modules.
*   **`console`** *(Planned)*: A dedicated living room console build.
    *   *Features*: Built on **Jovian-NixOS** for a SteamOS-like experience. Boots directly into Steam Gaming Mode with Gamescope and Decky Loader, with Niri as a desktop fallback.

## Repository Structure

The repository follows a strict separation of concerns between system-level (NixOS) and user-level (Home Manager) configurations, where every module is controlled via `my.system.*` or `my.home.*` options.

### Core Structure
*   `flake.nix`: The entry point. Defines inputs (`nixpkgs-unstable`, `nixpkgs-stable` fallback, `disko`, `home-manager`, `stylix`, `sops-nix`, `jovian`) and outputs.
*   `lib/mkHost.nix`: A custom factory function to generate host configurations, passing down `inputs`, `username`, `disks`, and `hostName` via `specialArgs`.
*   `hosts/`: Host-specific configurations (`desktop`, `laptop`, `console`, and shared `common/` mounts).
*   `modules/disko/`: Declarative Btrfs subvolume layout (`btrfs-layout.nix`).
*   `overlays/`: Custom overlays (`stable.nix` to provide packages from `nixpkgs-stable` on the unstable system).
*   `screenshots/`: Images used in this README.
*   `secrets/`: Encrypted secrets (`secrets.yaml`) managed by `sops-nix`.

### NixOS Modules (`modules/nixos/`)
*   **`app/`**: System-wide applications (`docker`, `nautilus`, `steam`, `virt-manager`, `wine`).
*   **`core/`**: Base system configuration (`boot`, `chattr-nocow`, `kernel`, `locale`, `nix`, `oomd`, `package`, `swap`, `tmpfiles`, `zsh`).
*   **`desktop/`**: Desktop environment and compositor setup (`codec`, `environment`, `fonts`, `getty`, `niri`, `stylix`, `uwsm`).
*   **`hardware/`**: Hardware-specific tweaks (`bluetooth`, `cpu`, `gpu`, `logind`, `pipewire`, `pipewire-jack`, `power`, `wireplumber-disable-hdmi-dp`).
*   **`network/`**: Networking and connectivity (`fail2ban`, `network`, `openssh`, `tailscale`, `zapret`).
*   **`security/`**: System security modules (`hyprlock`, `sops`).
*   **`service/`**: Background services and daemons (`polkit-gnome`, `restic`, `sunshine`, `sunshine-stream`, `tg-ws-proxy`).
*   **`user/`**: User account definition and Home Manager integration.

### Home Manager Modules (`modules/home/`)
*   **`backup/`**: Backup and sync utilities (`rsync`).
*   **`browser/`**: Web browsers (`firefox`).
*   **`cli/`**: Command-line tools (`btop`, `calcurse`, `diskwatch`, `fastfetch`, `neovim`, `nvtop`, `yazi`).
*   **`desktop/`**: User-level desktop apps and configs (`fuzzel`, `gtk`, `hypridle`, `hyprlock`, `mako`, `nautilus-dconf`, `niri`, `qt`, `swaybg`, `tomat`, `waybar`, `wl-clip-persist`, `wlogout`, `wlsunset`).
*   **`device/`**: Device-specific tools (`ios`).
*   **`devops/`**: DevOps tooling (`ansible`, `gh`, `git`, `glab`, `go`, `json-yaml`, `just`, `kubernetes`, `lazydocker`, `lazygit`, `lint`, `mosh`, `python`, `terraform`, `trivy`, `vscode`).
*   **`document/`**: Document viewers and editors (`libreoffice-qt`, `obsidian`, `qalculate-gtk`, `zathura`).
*   **`gaming/`**: Gaming tools (`mangohud`, `mesa-demos`, `obs-studio`, `pince`, `qbittorrent`).
*   **`guitar/`**: Audio production (`carla`, `reaper`, `yabridge`).
*   **`media/`**: Media players and tools (`coppwr`, `foliate`, `imv`, `kid3-qt`, `mpd`, `mpv`, `rmpc`, `satty`, `spectral-mic`).
*   **`messenger/`**: Communication apps (`telegram-desktop`, `webcord`).
*   **`security/`**: User-level security (`gpg`, `keepassxc`).
*   **`shell/`**: Shell environment (`direnv`, `fzf`, `kitty`, `starship`, `tmux`, `zoxide`, `zsh`).
*   **`system/`**: XDG directories, mime-types, and XWayland (`xdg-dir`, `xdg-mime`, `xwayland-satellite`).
*   **`windows/`**: Wine prefix management (`wine-prefix`).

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
