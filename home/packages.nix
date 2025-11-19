{ config, pkgs, ... }:

{
  home.packages = with pkgs; [
    # Screenshot tools
    grim
    slurp

    # Notification daemon
    dunst

    # File manager
    thunar

    # VS Code (FHS version for better extension support)
    vscode-fhs

    # Additional utilities
    htop
    tree
    ripgrep
    fd
    unzip
    zip
    p7zip
  ];
}

