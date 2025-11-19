{ config, pkgs, ... }:

{
  imports = [
    ./hardware.nix
    ./system.nix
    ./users.nix
    ./services.nix
    ./graphics.nix
    ./packages.nix
  ];
}

