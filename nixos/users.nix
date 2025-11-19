{ config, pkgs, ... }:

{
  # User configuration
  users.users.user = {
    isNormalUser = true;
    description = "Default User";
    extraGroups = [ "wheel" "video" "audio" "networkmanager" ];
    shell = pkgs.zsh;
  };

  # Enable sudo for wheel group
  security.sudo.wheelNeedsPassword = false;
}

