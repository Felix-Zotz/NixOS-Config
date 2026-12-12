{ pkgs, ... }:
let
  lanAddress = "192.168.178.176";
  internalCA = "/var/lib/caddy/.local/share/caddy/pki/authorities/local";
in
{
  services.caddy = {
    enable = true;

    extraConfig = ''
      http://${lanAddress} {
        handle /root.crt {
          root * ${internalCA}
          header Content-Type "application/x-x509-ca-cert"
          file_server
        }
        handle {
          respond 404
        }
      }
    '';

    virtualHosts = {
      "immich.home.arpa".extraConfig = ''
        tls internal
        reverse_proxy 127.0.0.1:2283
      '';
      "cloud.home.arpa".extraConfig = ''
        tls internal
        reverse_proxy 127.0.0.1:9200
      '';
      "opencode.home.arpa".extraConfig = ''
        tls internal
        reverse_proxy 127.0.0.1:4096
      '';
    };
  };

  services.dnsmasq = {
    enable = true;
    resolveLocalQueries = false;
    settings = {
      listen-address = [ lanAddress ];
      bind-interfaces = true;
      address = "/home.arpa/${lanAddress}";
      domain-needed = true;
      bogus-priv = true;
    };
  };

  systemd.services.dnsmasq = {
    wants = [ "network-online.target" ];
    after = [ "network-online.target" ];
    serviceConfig.RestartSec = "2s";
  };

  networking.firewall = {
    allowedTCPPorts = [
      53
      80
      443
    ];
    allowedUDPPorts = [ 53 ];
  };

  services.opencloud = {
    enable = true;
    package = pkgs.opencloud;
    address = "0.0.0.0";
    port = 9200;
    url = "http://192.168.178.176:9200";
    stateDir = "/var/lib/opencloud";
    environment = {
      STORAGE_USERS_POSIX_ROOT = "/mnt/hdd2";
    };
    environmentFile = "/etc/opencloud/secrets.env";
  };

  services.immich = {
    enable = true;
    host = "0.0.0.0";
    port = 2283;
    openFirewall = true;
    mediaLocation = "/mnt/sata-ssd";
    accelerationDevices = null;

    environment = {
      TZ = "Europe/Berlin";
    };

    settings = {
      machineLearning.duplicateDetection = {
        maxDistance = 0.04;
      };
      ffmpeg = {
        targetVideoCodec = "hevc";
        accel = "qsv";
        accelDecode = true;
        targetAudioCodec = "opus";
        acceptedVideoCodecs = [
          "hevc"
          "vp9"
          "av1"
        ];
        acceptedAudioCodecs = [
          "aac"
          "opus"
        ];
        temporalAQ = true;
        targetResolution = "1080";
        realtime = {
          enabled = true;
          resolutions = [
            720
            1080
            1440
          ];
        };
      };
      nightlyTasks = {
        startTime = "06:05";
      };
      image = {
        thumbnail = {
          quality = 70;
          format = "webp";
        };
        preview = {
          quality = 70;
          format = "webp";
        };
        fullsize = {
          enabled = true;
          format = "webp";
        };
      };
      backup.database = {
        enabled = true;
        cronExpression = "30 22 * * *";
      };
    };
  };

  users = {
    users.immich = {
      extraGroups = [
        "video"
        "render"
      ];
      uid = 999;
    };
    groups.immich.gid = 998;
  };

  systemd = {
    tmpfiles.rules = [
      "Z /mnt/sata-ssd - immich immich - -"
    ];
    services = {
      opencloud.unitConfig.RequiresMountsFor = "/mnt/hdd2";
      immich-server.unitConfig.RequiresMountsFor = "/mnt/sata-ssd";
    };
  };

  systemd.timers.scheduled-shutdown = {
    wantedBy = [ "timers.target" ];
    timerConfig = {
      OnCalendar = "22:45";
      Unit = "poweroff.target";
      Persistent = false;
    };
  };

  systemd.services.hd-idle = {
    description = "hd-idle - spin down idle HDDs";
    wantedBy = [ "multi-user.target" ];
    serviceConfig = {
      Type = "simple";
      ExecStart = ''
        ${pkgs.hd-idle}/bin/hd-idle -i 0 \
          -a /dev/disk/by-id/ata-ST1000DM003-1SB102_ZN15QTXL -i 600 \
          -a /dev/disk/by-id/ata-TOSHIBA_HDWD110_218TKVZFS -i 600
      '';
      Restart = "on-failure";
      RestartSec = "10s";
      ProtectSystem = "full";
      ProtectHome = true;
    };
  };

  powerManagement.cpuFreqGovernor = "powersave";
}
