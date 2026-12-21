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
    };

    services = {
      networking.registry.chibi.blocky.priority = mkForce 128;
    };
  };

  networking = {
    hostName = "chibi";
    hostId = "9245f27e";
  };

  boot.loader = {
    efi.canTouchEfiVariables = mkForce false;
    grub.efiInstallAsRemovable = true;
  };

  system.stateVersion = "26.11";
}
