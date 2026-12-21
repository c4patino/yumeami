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
    hostId = "2e70b4a8";
  };

  system.stateVersion = "26.11";
}
