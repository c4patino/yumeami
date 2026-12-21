{
  lib,
  namespace,
  ...
}: let
  inherit (lib.${namespace}) enabled;
in {
  ${namespace} = {
    bundles = {
      common = enabled;
      wsl = enabled;
    };
  };

  networking = {
    hostName = "arisu-windows";
    hostId = "c6cc4687";
  };

  system.stateVersion = "26.11";
}
