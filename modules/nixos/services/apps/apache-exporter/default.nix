{
  config,
  lib,
  namespace,
  pkgs,
  ...
}: let
  inherit (lib) mkIf mkMerge;
  inherit (lib.${namespace}) getAttrByNamespace hostHasService resolveServicePort waitForNetwork;
  inherit (config.networking) hostName;

  networkCfg = getAttrByNamespace config "${namespace}.services.networking";

  isEnabled = hostHasService networkCfg.registry hostName "apache-exporter";
  port = resolveServicePort networkCfg.registry "apache-exporter" 9117;
in {
  config = mkIf isEnabled {
    systemd.services.apache-exporter = mkMerge [
      {
        description = "Prometheus Apache exporter";
        wantedBy = ["multi-user.target"];
        after = ["httpd.service"];
        wants = ["httpd.service"];

        serviceConfig = {
          ExecStart = "${pkgs.apache_exporter}/bin/apache_exporter --scrape_uri=http://localhost/server-status?auto --web.listen-address=:${toString port}";
          Restart = "on-failure";
          RestartSec = "1s";
          DynamicUser = true;
        };
      }
      waitForNetwork
    ];
  };
}
