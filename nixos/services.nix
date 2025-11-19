{ config, pkgs, ... }:

{
  # NetworkManager for network management
  networking.networkmanager.enable = true;

  # Pipewire for audio
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    jack.enable = true;
  };

  # Polkit for privilege elevation
  security.polkit.enable = true;

  # Note: Sway is configured via Home Manager (wayland.windowManager.sway.enable)
  # Do NOT enable programs.sway.enable here as it will override Home Manager config
}

