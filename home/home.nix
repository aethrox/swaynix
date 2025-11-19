{ config, pkgs, ... }:

{
  imports = [
    ./sway/sway.nix
    ./waybar/waybar.nix
    ./programs.nix
    ./packages.nix
    ./theme.nix
  ];

  home.username = "user";
  home.homeDirectory = "/home/user";
  home.stateVersion = "24.11";

  # Font configuration
  fonts.fontconfig.enable = true;
}

