{ pkgs, config, ... }:
let
  flake = "~/.config/nixos#${config.networking.hostName}";
in
{
  programs = {
    bash.enable = true;
    fish.enable = true;
  };
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

  home.packages = with pkgs; [
    ripgrep
    fd
    bat
    ddcutil
    spotify-player
    pulseaudio
    tmux
  ];
  services.playerctld.enable = true;

  programs.home-manager.enable = true;

  home.shellAliases = {
    down = "systemctl poweroff";
    sus = "systemctl suspend";
    nix_update = "nix flake update --flake ~/.config/nixos";
    nix_build = "sudo nixos-rebuild build --flake ${flake}";
    nix_switch = "sudo nixos-rebuild switch --flake ${flake}";
    nix_dry-run = "sudo nixos-rebuild dry-run --flake ${flake}";
    nix_test = "sudo nixos-rebuild test --flake ${flake}";
  };
}
