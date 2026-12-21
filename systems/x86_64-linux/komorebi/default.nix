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
    inputs.nixos-wsl.nixosModules.default
  ];

  ${namespace} = {
    bundles = {
      common = enabled;
      wsl = enabled;
    };

    virtualization = {
      docker = enabled;
      podman = enabled;
    };
  };

  boot.kernel.sysctl."net.ipv4.ip_unprivileged_port_start" = 443;

  users.users.c4patino.openssh.authorizedKeys.keys = mkForce [];

  networking = {
    hostName = "komorebi";
    hostId = "c6cc4687";
  };

  system.stateVersion = "26.11";
}
