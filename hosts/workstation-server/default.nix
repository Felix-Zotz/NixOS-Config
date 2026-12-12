{ pkgs, ... }: {
  imports = [
    ./hardware.nix
    ./disko.nix

    ../../modules/nixos/audio.nix
    ../../modules/nixos/core.nix
    ../../modules/nixos/gpu-intel.nix
    ../../modules/nixos/llama-cpp.nix
    ../../modules/nixos/opencode.nix
    ../../modules/nixos/server-services.nix
    ../../modules/nixos/stylix.nix
    ../../modules/nixos/headless-boot.nix
    ../../modules/nixos/sway.nix
    ../../modules/nixos/syncthing.nix

    ../../users/felix
  ];

  networking.hostName = "Workstation-Server";

  boot.loader.systemd-boot = {
    enable = true;
    configurationLimit = 5;
  };
  boot.loader.efi.canTouchEfiVariables = true;
  boot.kernelPackages = pkgs.linuxPackages_latest;

  networking.useNetworkd = true;
  services.resolved.enable = true;
  networking.networkmanager.enable = false;
  networking.interfaces.enp2s0.ipv4.addresses = [
    {
      address = "192.168.178.176";
      prefixLength = 24;
    }
  ];
  networking.defaultGateway = {
    address = "192.168.178.1";
    interface = "enp2s0";
  };
  networking.nameservers = [
    "1.1.1.1"
    "192.168.178.1"
  ];

  fileSystems."/mnt/hdd1" = {
    device = "/dev/disk/by-uuid/1d0e5eac-e7f0-474f-8403-137b3b1fbecc";
    fsType = "ext4";
  };

  fileSystems."/mnt/hdd2" = {
    device = "/dev/disk/by-uuid/56bfe721-c392-4d7a-8cb9-fb5f6e8fd400";
    fsType = "ext4";
  };

  fileSystems."/mnt/sata-ssd" = {
    device = "/dev/disk/by-uuid/025f42c8-e879-4c3f-ac12-b294b651e1b5";
    fsType = "ext4";
  };

  system.stateVersion = "26.05";

  home-manager.users.felix.home.shellAliases = {
    nix_build = "sudo nixos-rebuild build --flake ~/.config/nixos#Workstation-Server";
    nix_switch = "sudo nixos-rebuild switch --flake ~/.config/nixos#Workstation-Server";
    nix_dry-run = "sudo nixos-rebuild dry-run --flake ~/.config/nixos#Workstation-Server";
    nix_test = "sudo nixos-rebuild test --flake ~/.config/nixos#Workstation-Server";
  };

  services.syncthing.settings = {
    gui.user = "workstation-server";
    devices = {
      "laptop-old" = {
        id = "MVTFPRM-UDZYEMD-2VWJTFS-LU232HO-JHQLRMM-OMCPXQU-MD2MGLV-NXYQKAF";
      };
    };
    folders = {
      "passwords" = {
        devices = [
          "laptop-old"
          "smartphone"
          "iPad"
        ];
      };
      "markdown" = {
        devices = [
          "laptop-old"
          "smartphone"
          "iPad"
        ];
      };
    };
  };

  boot.kernelParams = [
    "nvme_core.default_ps_max_latency_us=0" # disable NVMe APST
    "pcie_aspm=off"
    "processor.max_cstate=1"
    "intel_idle.max_cstate=1"
  ];
  powerManagement.scsiLinkPolicy = "max_performance"; # SATA LPM off (log shows lpm-pol 3)

}
