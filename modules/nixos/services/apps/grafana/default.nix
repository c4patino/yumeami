{
  config,
  lib,
  namespace,
  ...
}: let
  inherit (lib) mkIf mkMerge take;
  inherit (lib.${namespace}) getAttrByNamespace hostHasService mapTargetIP resolveDatabaseHost resolveDatabaseIP resolveServiceEntries resolveServicePort waitForNetwork;
  inherit (config.networking) hostName;

  pgCfg = getAttrByNamespace config "${namespace}.services.storage.postgresql";

  networkCfg = getAttrByNamespace config "${namespace}.services.networking";

  isEnabled = hostHasService networkCfg.registry hostName "grafana";
  port = resolveServicePort networkCfg.registry "grafana" 5500;
in {
  imports = [
    ./dashboards.nix
  ];

  config = mkIf isEnabled {
    services.grafana = {
      enable = true;
      settings = {
        server = {
          root_url = "https://grafana.yumeami.sh";
          domain = "grafana.yumeami.sh";
          enforce_domain = true;
          http_addr = "0.0.0.0";
          http_port = port;
        };

        users.allow_signup = false;
        "auth.anonymous".enabled = true;

        database = {
          type = "postgres";
          host = let
            ip = resolveDatabaseIP networkCfg.devices pgCfg.databases hostName "grafana";
          in "${ip}:5600";
          name = "grafana";
          user = "grafana";
          password = "$__file{${config.sops.secrets."db/grafana".path}}";

          max_idle_conn = 4;
          max_open_conn = 8;
        };

        panels.enable_alpha = true;

        security.secret_key = "SW2YcwTIb9zpOOhoPsMm";
      };

      provision = {
        datasources.settings.datasources =
          [
            {
              name = "Prometheus";
              type = "prometheus";
              uid = "prometheus";
              access = "proxy";
              isDefault = true;
              url = "http://localhost:${toString (resolveServicePort networkCfg.registry "prometheus" 9090)}";
              jsonData = {
                prometheusType = "prometheus";
                prometheusVersion = "2.x";
                timeInterval = "30s";
              };
            }
          ]
          ++ map (loki: {
            name = "Loki";
            type = "loki";
            uid = "loki";
            access = "proxy";
            url = "http://${mapTargetIP networkCfg.devices loki.host hostName}:${toString loki.port}";
          }) (take 1 (resolveServiceEntries "loki" networkCfg.registry));
      };
    };

    systemd.services.grafana = let
      dbHost = resolveDatabaseHost pgCfg.databases "grafana";
    in
      mkMerge [
        waitForNetwork
        (mkIf (dbHost == config.networking.hostName) {
          after = ["postgresql.service" "pgbouncer.service"];
          requires = ["postgresql.service" "pgbouncer.service"];
          serviceConfig = {
            RestartSec = lib.mkForce "1s";
          };
        })
      ];

    sops.secrets = let
      inherit (config.users.users) grafana;
    in {
      "db/grafana" = {
        owner = grafana.name;
        group = grafana.group;
      };
    };
  };
}
