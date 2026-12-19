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

  isEnabled = hostHasService networkCfg.registry hostName "seerr";
  port = resolveServicePort networkCfg.registry "seerr" 5055;
  dbHost = resolveDatabaseHost pgCfg.databases "seerr";
in {
  config = mkIf isEnabled {
    services.seerr = {
      enable = true;
      port = port;
    };

    systemd.services.seerr = let
      inherit (config.users.users) seerr;
      dbIp = resolveDatabaseIP networkCfg.devices pgCfg.databases hostName "seerr";
    in
      mkMerge [
        waitForNetwork
        {
          environment = {
            DB_TYPE = "postgres";
            DB_HOST = dbIp;
            DB_PORT = "5600";
            DB_USER = "seerr";
            DB_NAME = "seerr";
          };

          serviceConfig = {
            DynamicUser = mkForce false;
            User = seerr.name;
            Group = seerr.group;
            EnvironmentFile = config.sops.secrets."environment-file/seerr".path;
          };
        }
        (mkIf (dbHost == hostName) {
          after = ["postgresql.service" "pgbouncer.service"];
          requires = ["postgresql.service" "pgbouncer.service"];
          serviceConfig.RestartSec = "1s";
        })
      ];

    users = {
      users.seerr = {
        isSystemUser = true;
        group = "seerr";
      };

      groups.seerr = {};
    };

    sops.secrets."environment-file/seerr" = {
      restartUnits = ["seerr.service"];
    };

    ${namespace}.services.storage.impermanence.folders = [
      (mkPersistDir config "seerr" "/var/lib/seerr" "700")
    ];
  };
}
