{ config, lib, ... }:
let
  hostName = lib.toLower config.networking.hostName;
  hostDevices = {
    "laptop-old" = "MVTFPRM-UDZYEMD-2VWJTFS-LU232HO-JHQLRMM-OMCPXQU-MD2MGLV-NXYQKAF";
    "workstation-server" = "DL4EFRE-JRCNOUT-TUOW4R6-QUWUXN2-KN77LVK-EOLTYT3-HZQYRXV-K6GPAQT";
  };

  peers = lib.filterAttrs (name: _: name != hostName) hostDevices;
  folderDevices = lib.attrNames peers ++ [
    "smartphone"
    "iPad"
  ];
in
{
  services.syncthing = {
    enable = true;
    user = "felix";
    group = "users";
    dataDir = "/home/felix";
    openDefaultPorts = true;
    guiPasswordFile = "/etc/syncthing-gui-password";

    settings = {
      gui.user = hostName;
      devices = {
        "smartphone" = {
          id = "XZNB2O2-3Y7SP36-ZPVWYRW-ZWDTATB-S7SOK6Z-6ZCDQF6-PZKJWX6-TRGJHAE";
        };
        "iPad" = {
          id = "2Y7GOFV-BK6TBRO-DBZR7AE-LD6HUUC-KVPEPL2-KEPPL73-B5EQCTH-EXEGRQP";
        };
      }
      // lib.mapAttrs (_: id: { inherit id; }) peers;
      folders = {
        "passwords" = {
          id = "gz170-zeedj";
          path = "/home/felix/passwords";
          devices = folderDevices;
        };
        "markdown" = {
          id = "6ln2b-h7eva";
          path = "/home/felix/markdown";
          devices = folderDevices;
        };
      };
    };
  };
}
