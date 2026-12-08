{
  config,
  lib,
  namespace,
  ...
}: let
  inherit (lib) mkIf;
  inherit (lib.${namespace}) getAttrByNamespace hostHasService mapTargetIP mkPersistDir resolveServiceEntries resolveServicePort waitForNetwork;
  inherit (config.networking) hostName;

  networkCfg = getAttrByNamespace config "${namespace}.services.networking";
  registry = networkCfg.registry;

  nodeEntries = resolveServiceEntries "node-exporter" registry;
  apacheEntries = resolveServiceEntries "apache-exporter" registry;

  mkTargets = entries: defaultPort:
    entries
    |> map (entry: {
      targets = [
        "${mapTargetIP networkCfg.devices entry.host hostName}:${toString (entry.port or defaultPort)}"
      ];
      labels.host = entry.host;
    });

  monitorHost = resolveServiceEntries "monitor" registry;

  isEnabled = hostHasService registry hostName "prometheus";
  port = resolveServicePort registry "prometheus" 9090;
in {
  config = mkIf isEnabled {
    services.prometheus = {
      enable = true;
      port = port;

      retentionTime = "30d";

      checkConfig = "syntax-only";

      globalConfig = {
        scrape_interval = "15s";
        evaluation_interval = "15s";
      };

      scrapeConfigs = [
        {
          job_name = "node";
          static_configs = mkTargets nodeEntries 9100;
        }
        {
          job_name = "apache";
          static_configs = mkTargets apacheEntries 9117;
        }
        {
          job_name = "uptime-kuma";
          metrics_path = "/metrics";
          basic_auth = {
            username = "prometheus";
            password_file = config.sops.secrets."metrics/uptime-kuma".path;
          };
          static_configs = [
            {
              targets = let
                entry = builtins.head monitorHost;
              in ["${mapTargetIP networkCfg.devices entry.host hostName}:${toString (entry.port or 5200)}"];
            }
          ];
        }
      ];
    };

    systemd.services.prometheus = waitForNetwork;

    sops.secrets."metrics/uptime-kuma" = {};

    ${namespace}.services.storage.impermanence.folders = [
      (mkPersistDir config "prometheus" "/var/lib/prometheus2" "700")
    ];
  };
}
