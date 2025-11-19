{ config, pkgs, ... }:

{
  # Terminal
  programs.kitty = {
    enable = true;
    settings = {
      font_family = "Fira Code";
      font_size = 12;
      background = "#1e1e1e";
      foreground = "#d4d4d4";
    };
  };

  # Application launcher
  programs.wofi = {
    enable = true;
    settings = {
      width = 600;
      height = 400;
      location = "center";
      show = "drun";
    };
  };

  # Screen locking
  programs.swaylock = {
    enable = true;
    settings = {
      daemonize = true;
      show-failed-attempts = true;
    };
  };

  # Idle management
  programs.swayidle = {
    enable = true;
    timeouts = [
      {
        timeout = 300;
        command = "${pkgs.swaylock}/bin/swaylock -f";
      }
      {
        timeout = 600;
        command = "systemctl suspend";
      }
    ];
  };

  # Zsh shell
  programs.zsh = {
    enable = true;
    enableCompletion = true;
    enableAutosuggestions = true;
    syntaxHighlighting.enable = true;
    ohMyZsh = {
      enable = true;
      theme = "robbyrussell";
    };
  };

  # Git
  programs.git = {
    enable = true;
    userName = "user";
    userEmail = "user@example.com";
  };
}

