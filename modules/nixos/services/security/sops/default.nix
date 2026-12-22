{
  config,
  inputs,
  namespace,
  ...
}: {
  imports = [
    inputs.sops-nix.nixosModules.sops
  ];

  config = {
    sops = {
      defaultSopsFile = "${config.${namespace}.bundles.common.sopsPath}/secrets.yaml";
      defaultSopsFormat = "yaml";
    };
  };
}
