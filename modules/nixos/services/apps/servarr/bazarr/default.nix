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

  isEnabled = hostHasService networkCfg.registry hostName "bazarr";
  port = resolveServicePort networkCfg.registry "bazarr" 6767;
  dbHost = resolveDatabaseHost pgCfg.databases "bazarr";
in {
  config = mkIf isEnabled {
    services.bazarr = {
      enable = true;
      settings.general.port = port;
    };

    systemd.services.bazarr = let
      inherit (config.users.users) bazarr;
      dbIp = resolveDatabaseIP networkCfg.devices pgCfg.databases hostName "bazarr";
    in
      mkMerge [
        waitForNetwork
        {
          environment = {
            POSTGRES_ENABLED = "true";
            POSTGRES_HOST = "${dbIp}";
            POSTGRES_PORT = "5600";
            POSTGRES_DATABASE = "bazarr";
            POSTGRES_USERNAME = "bazarr";
          };

          serviceConfig = {
            DynamicUser = mkForce false;
            User = bazarr.name;
            Group = bazarr.group;
            UMask = mkForce "0002";
            EnvironmentFile = config.sops.secrets."environment-file/bazarr".path;
          };
        }
        (mkIf (dbHost == hostName) {
          after = ["postgresql.service" "pgbouncer.service"];
          requires = ["postgresql.service" "pgbouncer.service"];
          serviceConfig.RestartSec = "1s";
        })
      ];

    users = {
      users.bazarr = {
        isSystemUser = true;
        group = "bazarr";
        extraGroups = ["jellyfin" "qbittorrent"];
      };

      groups.bazarr = {};
    };

    sops.secrets."environment-file/bazarr" = {
      restartUnits = ["bazarr.service"];
    };

    ${namespace}.services.storage.impermanence.folders = [
      (mkPersistDir config "bazarr" "/var/lib/bazarr" "700")
    ];
  };
}
