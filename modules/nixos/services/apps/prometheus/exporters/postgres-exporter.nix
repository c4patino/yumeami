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

  isEnabled = hostHasService registry hostName "postgres-exporter";
  port = resolveServicePort registry "postgres-exporter" 9187;
in {
  config = mkIf isEnabled {
    assertions = [
      {
        assertion = config.services.postgresql.enable;
        message = "Host '${hostName}' declares postgres-exporter but does not run PostgreSQL.";
      }
    ];

    services.prometheus.exporters.postgres = {
      enable = true;
      port = port;

      runAsLocalSuperUser = true;
      dataSourceName = "user=postgres database=postgres host=/run/postgresql port=${toString config.services.postgresql.settings.port} sslmode=disable";
    };

    systemd.services.prometheus-postgres-exporter = {
      after = ["postgresql.service"];
      wants = ["postgresql.service"];
    };
  };
}
