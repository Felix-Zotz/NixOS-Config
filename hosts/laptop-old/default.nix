{ ... }: {
  imports = [
    ./hardware.nix

    ../../modules/nixos/audio.nix
    ../../modules/nixos/battery.nix
    ../../modules/nixos/bluetooth.nix
    ../../modules/nixos/boot.nix
    ../../modules/nixos/core.nix
    ../../modules/nixos/gpu.nix
    ../../modules/nixos/headless-boot.nix
    ../../modules/nixos/stylix.nix
    ../../modules/nixos/sway.nix
    ../../modules/nixos/syncthing.nix
    ../../modules/nixos/wireguard.nix

    ../../users/felix
  ];

  networking.hostName = "Laptop-old";
  networking.networkmanager.enable = true;

  system.stateVersion = "26.05";
}
