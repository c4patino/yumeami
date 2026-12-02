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
    (import ../../disko.nix {main = "/dev/sda";})
  ];

  #  TODO: delete the following impermanence directories once shiori comes back online
  # - /var/lib/containers
  # - /var/lib/docker
  # - /var/spool/slurmd

  ${namespace} = {
    bundles = {
      common = enabled;
      homelab = enabled;
      server = enabled;
    };

    services = {
      storage = {
        nfs.mounts = {
          servarr = {
            host = "nas";
            folder = "/volume1/servarr";
          };
          autobrr = {
            host = "arisu";
            folder = "/mnt/nfs/autobrr";
          };
        };
      };

      networking.registry.shiori.blocky.priority = mkForce 128;
    };
  };

  networking = {
    hostName = "shiori";
    hostId = "1a4ecbe3";
  };
}
