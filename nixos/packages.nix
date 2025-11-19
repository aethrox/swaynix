{ config, pkgs, ... }:

{
  # System-wide packages
  environment.systemPackages = with pkgs; [
    # Terminal
    kitty

    # Essential utilities
    git
    wget
    curl
    nano
    brightnessctl

    # Programming languages
    python3
    python3Packages.pip
    nodejs
    nodePackages.npm
    rustc
    cargo
    go
    gcc
    gnumake

    # Web browser
    google-chrome

    # Development tools
    htop
    tree
    ripgrep
    fd
    unzip
    zip
    p7zip
  ];
}

