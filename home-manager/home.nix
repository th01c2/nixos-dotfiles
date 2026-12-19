{ config, inputs, pkgs, ... }:

{
  imports = [
  ];

  home.username = "sebastian";
  home.homeDirectory = "/home/sebastian";
  home.stateVersion = "25.05";

  home.pointerCursor = {
    enable = true;
  };

  home.packages = with pkgs; [
  nerd-fonts.fira-code
  nerd-fonts.jetbrains-mono
  nerd-fonts.hack
  font-awesome
  inputs.pillbar.packages.${pkgs.stdenv.hostPlatform.system}.default
  (inputs.solidtime-native.lib.${pkgs.stdenv.hostPlatform.system}.mkPackage {
    endpoint = "http://10.0.0.1:8000";
    clientId = "01a28f1f-3d41-7160-9863-d25a4db2dc4b";
    redirectUri = "solidtime-native://oauth/callback";
  })
];

  stylix = {
    targets = {
      hyprpaper.enable = true;
      waybar.enable = true;
      foot.enable = true;
    };
    icons = {
      enable = true;
      package = pkgs.gruvbox-plus-icons;
      dark = "Gruvbox-Plus-Dark";
    };
};
  # Hyprland configuration symlink
  home.file = {
    # Hyprland Config
    ".config/hypr/hyprland.lua".source = ../config/hypr/hyprland.lua;

    # Hyprlock Config
    ".config/hypr/hyprlock.conf".source = ../config/hypr/hyprlock.conf;

    # Hypridle Config
    ".config/hypr/hypridle.conf".source = ../config/hypr/hypridle.conf;

    # Hyprpaper Config
    ".config/hypr/hyprpaper.conf".source = ../config/hypr/hyprpaper.conf;
    
    # Waybar Config
    ".config/waybar/config".source = ../config/waybar/config;
    ".config/waybar/style.css".source = ../config/waybar/style.css;

    # Foot Terminal Config
    ".config/foot/foot.ini".source = ../config/foot/foot.ini;

    # Shutdown Menu
    ".config/nwg-bar/bar.json".source = ../config/nwg-bar/bar.json;
    ".config/nwg-bar/style.css".source = ../config/nwg-bar/style.css;

    # Mako notification daemon
    ".config/mako/config".source = ../config/mako/config;

    # Fuzzel Config file
    ".config/fuzzel/fuzzel.ini".source = ../config/fuzzel/fuzzel.ini;  

    ".config/fastfetch/config.jsonc".source = ../config/fastfetch/config.jsonc;  

    # MPV Config
    ".config/mpv/mpv.conf".source = ../config/mpv/mpv.conf;

    # NeoVim config
    ".config/nvim/init.lua".source = ../config/nvim/init.lua;
  };
  
  # ============================
  # Desktop Entries for Commands
  home.file = {
    ".local/share/applications/nix-clean.desktop".text = ''
      [Desktop Entry]
      Name=NixOs Clean
      Exec=bash -c 'sudo nix-collect-garbage -d && nix store gc; read'
      Terminal=true
      Type=Application
      Icon=utilities-terminal
      Categories=System;
    '';

  };
  programs.home-manager.enable = true;

  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "x-scheme-handler/solidtime-native" =
        "io.github.th01c2.solidtime_native.desktop";
    };
  };

}
