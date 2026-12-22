{
  config,
  host,
  inputs,
  namespace,
  pkgs,
  ...
}: {
  imports = [
    inputs.sops-nix.homeManagerModules.sops
  ];

  config = {
    home.packages = with pkgs; [sops];

    sops = let
      inherit (config.${namespace}.bundles.common) cryptPath;
    in {
      age.keyFile = "${cryptPath}/age/${host}/keys.txt";

      defaultSopsFile = "${config.${namespace}.bundles.common.sopsPath}/secrets.yaml";
      defaultSopsFormat = "yaml";
    };
  };
}
