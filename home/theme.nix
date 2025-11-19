{ config, pkgs, ... }:

{
  # Theme switching script
  home.file.".local/bin/theme-switch" = {
    source = ../theme-switch.sh;
    executable = true;
  };

  # Create theme preference file
  home.file.".config/theme".text = "dark";

  # Waybar theme files
  home.file.".config/waybar/style-dark.css" = {
    source = ../waybar/style.css;
  };

  home.file.".config/waybar/style-light.css" = {
    source = ../waybar/style-light.css;
  };
}

