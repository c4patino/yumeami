{
  config,
  lib,
  namespace,
  ...
}: let
  inherit (lib) mkForce mkIf mkMerge;
  inherit (lib.${namespace}) getAttrByNamespace hostHasService mapTargetIP mkPersistDir resolveServiceEntries resolveServicePort waitForNetwork;
  inherit (config.users) users;
  inherit (config.networking) hostName;

  networkCfg = getAttrByNamespace config "${namespace}.services.networking";
  registry = networkCfg.registry;

  isEnabled = hostHasService registry hostName "alertmanager";
  port = resolveServicePort registry "alertmanager" 9093;

  ntfy = builtins.head (resolveServiceEntries "ntfy" registry);
  ntfyUrl = "http://${mapTargetIP networkCfg.devices ntfy.host hostName}:${toString ntfy.port}";
in {
  config = mkIf isEnabled {
    services.prometheus.alertmanager = {
      enable = true;
      port = port;

      webExternalUrl = "https://alertmanager.yumeami.sh";

      configuration = {
        route = {
          receiver = "ntfy";
          group_by = ["alertname" "host"];
          group_wait = "30s";
          group_interval = "5m";
          repeat_interval = "4h";
        };

        receivers = [
          {
            name = "ntfy";
            webhook_configs = [
              {
                url = "${ntfyUrl}/prometheus?template=alertmanager";
                send_resolved = true;
                http_config.basic_auth = {
                  username = "prometheus";
                  password_file = config.sops.secrets."ntfy/prometheus".path;
                };
              }
            ];
          }
        ];
      };
    };

    systemd.services.alertmanager = mkMerge [
      waitForNetwork
      {
        serviceConfig = {
          DynamicUser = mkForce false;
          User = users.alertmanager.name;
          Group = users.alertmanager.group;
        };
      }
    ];

    users = {
      users.alertmanager = {
        isSystemUser = true;
        group = "alertmanager";
      };

      groups.alertmanager = {};
    };

    sops.secrets."ntfy/prometheus" = {
      owner = users.alertmanager.name;
      restartUnits = ["alertmanager.service"];
    };

    ${namespace}.services.storage.impermanence.folders = [
      (mkPersistDir config "alertmanager" "/var/lib/alertmanager" "700")
    ];
  };
}
