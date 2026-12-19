{
  config,
  lib,
  namespace,
  ...
}: let
  inherit (lib) mkForce mkIf mkMerge;
  inherit (lib.${namespace}) getAttrByNamespace hostHasService mkPersistDir resolveDatabaseHost resolveDatabaseIP resolveServicePort waitForNetwork;
  inherit (config.networking) hostName;

  networkCfg = getAttrByNamespace config "${namespace}.services.networking";
  pgCfg = getAttrByNamespace config "${namespace}.services.storage.postgresql";

  isEnabled = hostHasService networkCfg.registry hostName "radarr";
  port = resolveServicePort networkCfg.registry "radarr" 7878;
  dbHost = resolveDatabaseHost pgCfg.databases "radarr";
in {
  config = mkIf isEnabled {
    services.radarr = {
      enable = true;

      environmentFiles = [
        config.sops.secrets."environment-file/radarr".path
      ];

      settings = {
        server.port = port;
        postgres = {
          host = resolveDatabaseIP networkCfg.devices pgCfg.databases hostName "radarr";
          port = 5600;
          user = "radarr";
          maindb = "radarr";
          logdb = "radarr-log";
        };
      };
    };

    systemd.services.radarr = let
      inherit (config.users.users) radarr;
    in
      mkMerge [
        waitForNetwork
        {
          serviceConfig = {
            DynamicUser = mkForce false;
            User = radarr.name;
            Group = radarr.group;
            UMask = mkForce "0002";
          };
        }
        (mkIf (dbHost == hostName) {
          after = ["postgresql.service" "pgbouncer.service"];
          requires = ["postgresql.service" "pgbouncer.service"];
          serviceConfig.RestartSec = "1s";
        })
      ];

    users = {
      users.radarr = {
        isSystemUser = true;
        group = "radarr";
        extraGroups = ["jellyfin" "qbittorrent"];
      };

      groups.radarr = {};
    };

    sops.secrets."environment-file/radarr" = {
      restartUnits = ["radarr.service"];
    };

    ${namespace}.services.storage.impermanence.folders = [
      (mkPersistDir config "radarr" "/var/lib/radarr" "700")
    ];
  };
}
