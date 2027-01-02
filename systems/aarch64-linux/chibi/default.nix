{
  lib,
  namespace,
  ...
}: let
  inherit (lib) mkForce;
  inherit (lib.${namespace}) enabled;
in {
  imports = [
    ./hardware-configuration.nix
  ];

  ${namespace} = {
    bundles = {
      common = enabled;
      homelab = enabled;
      server = enabled;
    };

    hardware.disko = {
      enable = true;
      main = "/dev/mmcblk1";
      swapSize = null;
    };

    services = {
      networking.registry.chibi.blocky.priority = mkForce 128;
    };
  };

  networking = {
    hostName = "chibi";
    hostId = "9245f27e";
  };

  boot = {
    loader = {
      efi.canTouchEfiVariables = mkForce false;
      grub.efiInstallAsRemovable = true;
    };

    kernelParams = ["zfs.zfs_arc_max=${toString (2 * 1024 * 1024 * 1024)}"];
  };

  zramSwap = {
    enable = true;
    algorithm = "zstd";
    memoryPercent = 50;
  };

  system.stateVersion = "26.11";
}
