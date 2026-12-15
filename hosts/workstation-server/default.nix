{ ... }: {
  imports = [
    ./hardware.nix
    ./disko.nix

    ../../modules/nixos/audio.nix
    ../../modules/nixos/boot.nix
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

  boot.kernelParams = [
    "nvme_core.default_ps_max_latency_us=0" # disable NVMe APST
    "pcie_aspm=off"
    "processor.max_cstate=1"
    "intel_idle.max_cstate=1"
  ];
  powerManagement.scsiLinkPolicy = "max_performance"; # SATA LPM off (log shows lpm-pol 3)

}
