{
  config,
  lib,
  namespace,
  ...
}: let
  inherit (lib) mkIf;
  inherit (lib.${namespace}) getAttrByNamespace hostHasService resolveServicePort;
  inherit (config.networking) hostName;

  networkCfg = getAttrByNamespace config "${namespace}.services.networking";
  registry = networkCfg.registry;

  isEnabled = hostHasService networkCfg.registry hostName "node-exporter";
  port = resolveServicePort registry "node-exporter" 9100;
in {
  config = mkIf isEnabled {
    services.prometheus.exporters.node = {
      enable = true;
      port = port;
      enabledCollectors = ["systemd"];
    };
  };
}
