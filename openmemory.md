# SwayNix Project Documentation

## Overview

Modular NixOS flake configuration system with Sway window manager, Home Manager integration, hybrid graphics support (Intel UHD 630 / NVIDIA GTX 1660 Ti), and theme switching capabilities.

## Architecture

### Flake Structure
- **Root**: `flake.nix` - Defines inputs (nixpkgs, home-manager, flake-utils) and outputs (nixosConfigurations, homeConfigurations)
- **System Configuration**: `nixos/` - Modular NixOS system configuration
- **User Configuration**: `home/` - Modular Home Manager user configuration

### Module Organization

#### NixOS Modules (`nixos/`)
- `configuration.nix` - Main entry point, imports all system modules
- `hardware.nix` - NVIDIA hybrid graphics configuration with Prime offloading
- `system.nix` - System settings (timezone: Europe/Istanbul, locale: tr_TR.UTF-8)
- `users.nix` - User configuration (user: "user", groups: wheel, video, audio, networkmanager)
- `services.nix` - System services (NetworkManager, Pipewire, Polkit, Sway)
- `graphics.nix` - Graphics-related settings
- `packages.nix` - System-wide packages (kitty, git, wget, nano, Chrome, programming languages)

#### Home Manager Modules (`home/`)
- `home.nix` - Main entry point, imports all home modules
- `programs.nix` - Program configurations (kitty, wofi, swaylock, swayidle, zsh, git)
- `packages.nix` - User packages (grim, slurp, dunst, thunar, vscode-fhs, utilities)
- `theme.nix` - Theme switching setup (script installation, theme files)
- `sway/sway.nix` - Sway window manager module
- `sway/config` - Sway configuration file (keybindings, appearance, autostart)
- `waybar/waybar.nix` - Waybar status bar module
- `waybar/config` - Waybar JSON configuration
- `waybar/style.css` - Dark theme CSS
- `waybar/style-light.css` - Light theme CSS
- `theme-switch.sh` - Theme switching script (toggles dark/light, updates Sway/Waybar/Kitty)

## Key Components

### Sway Window Manager
- Modifier: Mod4 (Super/Windows key)
- Terminal: kitty
- Launcher: wofi
- Keybindings: Standard vim-style navigation (h/j/k/l), workspace switching (1-10), theme toggle (Mod+Shift+t)
- Auto-start: swayidle, nm-applet, waybar, swaybg, theme restoration

### Waybar Status Bar
- Modules: workspaces, cpu, memory, battery, network, pulseaudio, clock, tray
- Themes: Dark (default) and Light (switchable)
- Position: Top

### Theme Switching
- Script: `~/.local/bin/theme-switch`
- Keybinding: Mod+Shift+t
- Persistence: `~/.config/theme` file
- Updates: Waybar CSS, Sway colors, Kitty terminal, wallpaper

### Hybrid Graphics
- NVIDIA Prime offloading enabled
- Intel UHD 630 (integrated) + NVIDIA GTX 1660 Ti (dedicated)
- Modesetting enabled for offload mode
- XWayland enabled for compatibility

## User Defined Namespaces

- [Leave blank - user populates]

## Patterns

### Modular Configuration
- Each concern separated into its own module file
- Main configuration files import all sub-modules
- Clear separation between system and user configuration

### Theme Management
- Theme preference stored in `~/.config/theme`
- CSS files copied/swapped for theme switching
- IPC commands used for dynamic Sway color updates
- Waybar reloaded after theme change

### Package Organization
- System packages: Development tools, system utilities
- User packages: GUI applications, user-specific tools
- VS Code: FHS version for better extension compatibility

## Configuration Details

### System Settings
- Timezone: Europe/Istanbul
- Locale: tr_TR.UTF-8
- Default user: "user"
- Shell: zsh
- Boot: systemd-boot

### Services
- NetworkManager: Network management
- Pipewire: Audio (ALSA, PulseAudio, JACK)
- Polkit: Privilege elevation
- Sway: Window manager (auto-started, no display manager)

### Development Tools
- Languages: Python 3, Node.js, Rust, Go
- Editors: nano, VS Code (FHS)
- Build tools: gcc, gnumake
- Utilities: git, wget, curl, htop, tree, ripgrep, fd

