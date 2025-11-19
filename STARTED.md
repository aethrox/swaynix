## DETAILED NIXOS SWAY/FLAKE CONFIGURATION PROMPT

Generate the following comprehensive and highly-modular files for a NixOS system utilizing Flakes. This configuration is tailored for a modern laptop with hybrid graphics (Intel UHD 630 / NVIDIA GTX 1660 Ti) and focuses on a Sway/Wayland environment.

### I. Flake Entrypoint (Root)

**1. `flake.nix` (Nix Flake Definition):**

* Define the flake structure with **`nixos`** and **`home-manager`** inputs.
* Set the `flake-utils` for simplified system definitions.
* Define a single `nixosConfigurations` output named `nixos-laptop`.
* Define a single `homeConfigurations` output named `user`.
* Ensure both the NixOS configuration and the Home Manager configuration point to the respective modular files.

### II. NixOS System Configuration (Hardware & Services)

**1. `nixos/configuration.nix` (System Configuration):**

* This is the entry point for system-level settings.
* Set the timezone to `Europe/Istanbul` and the locale to `tr_TR.UTF-8`.
* Define the default user: `username = "user"`, primary group `users`, and secondary groups `wheel`, `video`, `audio`, `networkmanager`.
* Enable essential services: `NetworkManager`, `Sway`, `Polkit`, and `pipewire` for audio.
* **Crucially, configure hybrid graphics support:**
    * Enable the **NVIDIA** driver stack and set the Prime offloading configuration (for using the dedicated GPU only when needed, which is ideal for Monster laptops).
    * Set the necessary XWayland configuration for compatibility.
* Set the default shell for the user to `zsh`.
* **Import the Home Manager module** from the local flake and link it to the user.
* Set the necessary system packages, including a terminal that works under Wayland (`kitty`) and essential utilities (`git`, `wget`).
* The system should boot with the display manager automatically starting Sway (no GDM/LightDM needed).

### III. Home Manager Configuration (User Experience)

**1. `home/home.nix` (User-Level Configuration):**

* This defines the user environment (Sway, dotfiles, programs).
* Set the user and state version.
* Enable **Sway** via `wayland.windowManager.sway.enable = true`.
* Enable the following programs declaratively:
    * **`kitty`** terminal.
    * **`wofi`** application launcher.
    * **`waybar`** status bar.
    * **`swaylock`** and **`swayidle`** for screen locking/management.
* Define `home.packages` for necessary applications not handled declaratively: `grim`, `slurp`, `dunst` (minimalist notification daemon).
* Set the default font configuration (e.g., `font-config` setup).
* Import the modular Sway configuration file (`./sway/config`).

### IV. Sway & Waybar Dotfiles (Minimalist Aesthetics)

**1. `home/sway/config` (Sway Modular Configuration):**

* Define the primary modifier (`set $mod Mod4`).
* Include the core keybindings for:
    * Launching Kitty (`$mod + Return`).
    * Launching Wofi (`$mod + d`).
    * Killing/Exiting.
    * Workspace and Focus switching (`$mod + 1-10`, `$mod + h/j/k/l`).
    * **Volume control** using `pactl`.
* Set appearance rules (minimal gaps, no borders).
* Configure the autostart section: `exec swayidle` and `exec nm-applet`.
* Set the default wallpaper using `swaybg`.

**2. `home/waybar/config` (Minimal Waybar Configuration):**

* A simple JSON configuration showing: `sway/workspaces`, `cpu`, `memory`, `battery`, `network`, `pulseaudio`, and `clock`.

**3. `home/waybar/style.css` (Waybar Minimal CSS):**

* Provide clean, dark, and minimalist CSS for Waybar, focusing on readability and low visual clutter (no excessive gradients/shadows).

### V. Required Output

Generate the complete, runnable content for all files defined above.