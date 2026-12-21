{
  inputs,
  lib,
  namespace,
  ...
}: let
  inherit (lib) mkForce;
  inherit (lib.${namespace}) enabled;
in {
  imports = [
    ./hardware-configuration.nix

    inputs.disko.nixosModules.default
    (import ../../disko.nix {main = "/dev/nvme0n1";})
  ];

  ${namespace} = {
    bundles = {
      common = enabled;
      homelab = enabled;
      server = enabled;
    };

    virtualization = {
      docker = enabled;
      podman = enabled;
    };

    hardware = {
      amd = enabled;
    };

    services = {
      ci = {
        forgejo-runner = {
          enable = true;
          capacity = 4;
          connections.default = {
            url = "https://git.cpatino.com";
            uuid = "f5092450-c852-470b-9088-3e87df29ea65";
          };
        };
        woodpecker.runners.primary = {
          enable = true;
          capacity = 4;
        };
      };

      storage = {
        redis = enabled;
        samba.mounts = {
          shared = {
            host = "arisu";
            folder = "shared";
          };
        };
        nfs.mounts = {
          servarr = {
            host = "nas";
            folder = "/volume1/servarr";
          };
        };
      };

      networking.registry.chibi.blocky.priority = mkForce 128;
    };
  };

  boot.binfmt = {
    emulatedSystems = ["aarch64-linux"];
    preferStaticEmulators = true;
  };

  networking = {
    hostName = "tsuki";
    hostId = "3d19e767";
  };

  system.stateVersion = "26.11";
}
