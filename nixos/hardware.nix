{ config, pkgs, ... }:

{
  # Enable NVIDIA hybrid graphics with Prime offloading
  hardware.nvidia = {
    modesetting.enable = true;
    powerManagement.enable = true;
    prime = {
      offload.enable = true;
      nvidiaBusId = "PCI:1:0:0";
      intelBusId = "PCI:0:2:0";
    };
  };

  # Enable XWayland for compatibility
  hardware.nvidia.xwayland.enable = true;

  # OpenGL support
  hardware.opengl = {
    enable = true;
    driSupport = true;
    driSupport32Bit = true;
  };
}

