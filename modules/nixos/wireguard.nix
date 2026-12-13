{ config, lib, ... }:
let
  cfg = config.services.wireguard-client;
in
{
  options.services.wireguard-client = {
    enable = lib.mkEnableOption "WireGuard client tunnel";

    interfaceName = lib.mkOption {
      type = lib.types.str;
      default = "fritzbox";
      description = ''
        Name of the WireGuard interface and its systemd unit.
      '';
    };

    addresses = lib.mkOption {
      type = with lib.types; listOf str;
      default = [ ];
      example = [
        "192.168.178.201/24"
        "fdff:7834:3a62::201/64"
      ];
      description = ''
        Tunnel addresses assigned to this device. The prefixes also create
        the connected routes for the home network.
      '';
    };

    privateKeyFile = lib.mkOption {
      type = lib.types.str;
      default = "/etc/wireguard/${cfg.interfaceName}.key";
      description = ''
        Path to this device's private key. The file is not managed by Nix and
        must exist before activation.
      '';
    };

    presharedKeyFile = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = "/etc/wireguard/${cfg.interfaceName}.psk";
      description = ''
        Path to the preshared key, or null to disable the preshared key.
      '';
    };

    allowedIPsAsRoutes = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = ''
        Whether to replace the connected routes with routes derived from the
        peer's allowed IPs. The default keeps the routes created by
        {option}`addresses` and only carries home-network traffic.
      '';
    };

    peer = {
      name = lib.mkOption {
        type = lib.types.str;
        default = "fritzbox";
        description = "Peer name used in the generated WireGuard configuration.";
      };

      publicKey = lib.mkOption {
        type = lib.types.str;
        default = "nlpgKXxIIaX3gH61kz/MrGE7RgalUU5NNlXe92R6+wA=";
        description = "Peer public key. The default is the home FRITZ!Box.";
      };

      endpoint = lib.mkOption {
        type = lib.types.str;
        default = "geauyikze9x8zn2q.myfritz.net:58689";
        description = "Peer endpoint host and port.";
      };

      allowedIPs = lib.mkOption {
        type = with lib.types; listOf str;
        default = [
          "192.168.178.0/24"
          "fdff:7834:3a62::/64"
        ];
        description = "Networks routed through the tunnel.";
      };

      persistentKeepalive = lib.mkOption {
        type = lib.types.ints.positive;
        default = 25;
        description = "Persistent keepalive interval in seconds.";
      };
    };

    dns = {
      server = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = "192.168.178.176";
        description = ''
          DNS server to use through the tunnel, or null to leave DNS
          configuration untouched.
        '';
      };

      domain = lib.mkOption {
        type = lib.types.str;
        default = "home.arpa";
        description = "Split-DNS domain routed through the tunnel.";
      };
    };
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = cfg.addresses != [ ];
        message = "services.wireguard-client.addresses must not be empty";
      }
      {
        assertion = cfg.peer.publicKey != "";
        message = "services.wireguard-client.peer.publicKey must not be empty";
      }
      {
        assertion = cfg.peer.endpoint != "";
        message = "services.wireguard-client.peer.endpoint must not be empty";
      }
      {
        assertion = cfg.dns.server == null || config.services.resolved.enable;
        message = ''
          services.wireguard-client.dns.server requires systemd-resolved
          (services.resolved.enable = true).
        '';
      }
    ];

    systemd.tmpfiles.rules = [ "d /etc/wireguard 0700 root root -" ];

    networking.wireguard.interfaces.${cfg.interfaceName} = {
      ips = cfg.addresses;
      inherit (cfg) privateKeyFile allowedIPsAsRoutes;

      postSetup = lib.mkIf (cfg.dns.server != null) ''
        ${config.systemd.package}/bin/resolvectl dns ${cfg.interfaceName} ${cfg.dns.server}
        ${config.systemd.package}/bin/resolvectl domain ${cfg.interfaceName} '~${cfg.dns.domain}'
      '';

      peers = [
        ({
          inherit (cfg.peer) name publicKey endpoint allowedIPs persistentKeepalive;
        }
        // lib.optionalAttrs (cfg.presharedKeyFile != null) {
          presharedKeyFile = cfg.presharedKeyFile;
        })
      ];
    };
  };
}
