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
    hostName = "kokoro-windows";
    hostId = "98fb2503";
  };

  system.stateVersion = "26.11";
}
