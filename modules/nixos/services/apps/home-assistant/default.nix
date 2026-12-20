{
  config,
  lib,
  namespace,
  ...
}: let
  inherit (lib) mkIf mkMerge;
  inherit (lib.${namespace}) getAttrByNamespace hostHasService mkPersistDir resolveDatabaseHost resolveServicePort waitForNetwork;
  inherit (config.networking) hostName;

  networkCfg = getAttrByNamespace config "${namespace}.services.networking";
  pgCfg = getAttrByNamespace config "${namespace}.services.storage.postgresql";

  isEnabled = hostHasService networkCfg.registry hostName "homeassistant";
  port = resolveServicePort networkCfg.registry "homeassistant" 8123;
  dbHost = resolveDatabaseHost pgCfg.databases "homeassistant";

  hassCfg = config.services.home-assistant;
in {
  config = mkIf isEnabled {
    assertions = [
      {
        assertion = dbHost == hostName;
        message = "home-assistant connects to postgres over the local unix socket, so the 'homeassistant' database must live on ${hostName} (found on ${dbHost}).";
      }
    ];

    services.home-assistant = {
      enable = true;

      extraComponents = [
        "default_config"
        "esphome"
        "isal"
        "met"
        "radio_browser"
      ];

      extraPackages = ps: [ps.psycopg2];

      config = {
        default_config = {};

        http = {
          server_port = port;
          use_x_forwarded_for = true;
          trusted_proxies = [
            "127.0.0.1"
            "::1"
            "100.64.0.0/10"
          ];
        };

        recorder.db_url = "postgresql://homeassistant@/homeassistant?host=/run/postgresql&port=5601";

        "automation ui" = "!include automations.yaml";
        "scene ui" = "!include scenes.yaml";
        "script ui" = "!include scripts.yaml";
      };
    };

    systemd = {
      services.home-assistant = mkMerge [
        waitForNetwork
        {
          after = ["postgresql.service"];
          requires = ["postgresql.service"];
          serviceConfig.RestartSec = "1s";
        }
      ];

      tmpfiles.rules = [
        "f ${hassCfg.configDir}/automations.yaml 0644 hass hass"
        "f ${hassCfg.configDir}/scenes.yaml 0644 hass hass"
        "f ${hassCfg.configDir}/scripts.yaml 0644 hass hass"
      ];
    };

    ${namespace}.services.storage.impermanence.folders = [
      (mkPersistDir config "hass" hassCfg.configDir "700")
    ];
  };
}
