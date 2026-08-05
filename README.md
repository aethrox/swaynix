# NixOS Sway Configuration

A modular NixOS flake configuration with Sway window manager, Home Manager integration, hybrid graphics support, and theme switching capabilities.

> **Status:** work in progress. This config runs on my own machine, but I haven't fully verified it end to end on a clean install, so parts of it may be incomplete or need adjustment for your hardware. Review the files before applying, especially `nixos/hardware.nix` and `nixos/users.nix`.

## Structure

```
.
├── flake.nix                 # Root flake definition
├── nixos/                    # NixOS system configuration
│   ├── configuration.nix     # Main system configuration
│   ├── hardware.nix         # Hardware configuration (NVIDIA hybrid graphics)
│   ├── system.nix           # System settings (timezone, locale)
│   ├── users.nix            # User configuration
│   ├── services.nix         # System services
│   ├── graphics.nix         # Graphics settings
│   └── packages.nix         # System packages
└── home/                     # Home Manager configuration
    ├── home.nix             # Main home configuration
    ├── programs.nix         # Program configurations
    ├── packages.nix         # User packages
    ├── theme.nix            # Theme switching setup
    ├── theme-switch.sh      # Theme switching script
    ├── sway/                # Sway window manager
    │   ├── sway.nix         # Sway module
    │   └── config            # Sway configuration file
    └── waybar/              # Waybar status bar
        ├── waybar.nix       # Waybar module
        ├── config           # Waybar JSON configuration
        ├── style.css        # Dark theme CSS
        └── style-light.css  # Light theme CSS
```

## Features

- **Sway Window Manager**: Tiling window manager for Wayland
- **Hybrid Graphics**: NVIDIA Prime offloading support (Intel UHD 630 / NVIDIA GTX 1660 Ti)
- **Theme Switching**: Toggle between dark and light themes (Mod+Shift+t)
- **Development Tools**: VS Code, Chrome, Python, Node.js, Rust, Go
- **Minimalist Aesthetics**: Clean, dark theme by default

## Usage

Installing on a fresh machine? See [INSTALL.md](INSTALL.md) for a full walkthrough (disk partitioning, bus ID detection, first boot).

### Building the Configuration

```bash
# Build NixOS configuration
sudo nixos-rebuild switch --flake .#nixos-laptop

# Build Home Manager configuration
home-manager switch --flake .#user
```

### Theme Switching

Press `Mod+Shift+t` to toggle between dark and light themes. The theme preference is saved and restored on startup.

## Configuration

### NVIDIA Bus IDs

You may need to adjust the NVIDIA bus IDs in `nixos/hardware.nix`. Find your bus IDs with:

```bash
lspci | grep VGA
```

Update the `nvidiaBusId` and `intelBusId` accordingly.

### User Configuration

Edit `nixos/users.nix` to change the default username and groups.

**Security Note:** The default configuration sets `security.sudo.wheelNeedsPassword = false`, which allows passwordless sudo for the wheel group. For multi-user systems or enhanced security, consider setting this to `true` or using `security.sudo.extraRules` for more granular control.

### Packages

- System packages: `nixos/packages.nix`
- User packages: `home/packages.nix`

## Requirements

- NixOS with flakes enabled
- Home Manager
- NVIDIA graphics card with Prime offloading support

