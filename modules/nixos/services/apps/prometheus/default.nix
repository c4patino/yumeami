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
  blockyEntries = resolveServiceEntries "blocky-metrics" registry;
  postgresEntries = resolveServiceEntries "postgres-exporter" registry;
  alertmanagerEntries = resolveServiceEntries "alertmanager" registry;
  lokiEntries = resolveServiceEntries "loki" registry;
  alloyEntries = resolveServiceEntries "alloy" registry;

  mkTargets = entries: defaultPort:
    entries
    |> map (entry: {
      targets = [
        "${mapTargetIP networkCfg.devices entry.host hostName}:${toString (entry.port or defaultPort)}"
      ];
      labels = {
        host = entry.host;
        instance = entry.host;
      };
    });

  monitorEntries = resolveServiceEntries "monitor" registry;

  isEnabled = hostHasService registry hostName "prometheus";
  port = resolveServicePort registry "prometheus" 9090;
in {
  imports = [
    ./exporters/node-exporter.nix
    ./exporters/postgres-exporter.nix
    ./rules.nix
  ];

  config = mkIf isEnabled {
    services.prometheus = {
      enable = true;
      port = port;

      retentionTime = "30d";

      webExternalUrl = "https://prometheus.yumeami.sh";

      checkConfig = "syntax-only";

      alertmanagers = [
        {
          static_configs = [
            {
              targets =
                alertmanagerEntries
                |> map (entry: "${mapTargetIP networkCfg.devices entry.host hostName}:${toString entry.port}");
            }
          ];
        }
      ];

      globalConfig = {
        scrape_interval = "15s";
        evaluation_interval = "15s";
      };

      scrapeConfigs = [
        {
          job_name = "prometheus";
          static_configs = [
            {
              targets = ["127.0.0.1:${toString port}"];
              labels = {
                host = hostName;
                instance = hostName;
              };
            }
          ];
        }
        {
          job_name = "node";
          static_configs = mkTargets nodeEntries 9100;
        }
        {
          job_name = "apache";
          static_configs = mkTargets apacheEntries 9117;
        }
        {
          job_name = "blocky";
          static_configs = mkTargets blockyEntries 4000;
        }
        {
          job_name = "postgres";
          static_configs = mkTargets postgresEntries 9187;
        }
        {
          job_name = "alertmanager";
          static_configs = mkTargets alertmanagerEntries 9093;
        }
        {
          job_name = "loki";
          static_configs = mkTargets lokiEntries 3100;
        }
        {
          job_name = "alloy";
          static_configs = mkTargets alloyEntries 12345;
        }
        {
          job_name = "uptime-kuma";
          metrics_path = "/metrics";
          basic_auth = {
            username = "prometheus";
            password_file = config.sops.secrets."uptime-kuma/key".path;
          };
          static_configs = mkTargets monitorEntries 5200;
        }
      ];
    };

    systemd.services.prometheus = waitForNetwork;

    sops.secrets."uptime-kuma/key".owner = "prometheus";

    ${namespace}.services.storage.impermanence.folders = [
      (mkPersistDir config "prometheus" "/var/lib/prometheus2" "700")
    ];
  };
}
