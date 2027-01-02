{
  config,
  lib,
  namespace,
  ...
}: let
  inherit (lib) mkIf mkMerge;
  inherit (lib.${namespace}) getAttrByNamespace hostHasService mkPersistDir resolveServicePort waitForNetwork;
  inherit (config.networking) hostName;

  networkCfg = getAttrByNamespace config "${namespace}.services.networking";
  registry = networkCfg.registry;

  isEnabled = hostHasService registry hostName "loki";
  port = resolveServicePort registry "loki" 3100;

  dataDir = config.services.loki.dataDir;
in {
  config = mkIf isEnabled {
    services.loki = {
      enable = true;

      configuration = {
        auth_enabled = false;

        server = {
          http_listen_address = "0.0.0.0";
          http_listen_port = port;
          grpc_listen_address = "127.0.0.1";
          grpc_listen_port = 9096;
          log_level = "warn";
        };

        common = {
          path_prefix = dataDir;
          replication_factor = 1;
          instance_addr = "127.0.0.1";
          ring.kvstore.store = "inmemory";
          storage.filesystem = {
            chunks_directory = "${dataDir}/chunks";
            rules_directory = "${dataDir}/rules";
          };
        };

        ingester.max_chunk_age = "24h";

        querier.max_concurrent = 2;

        schema_config.configs = [
          {
            from = "2026-12-01";
            store = "tsdb";
            object_store = "filesystem";
            schema = "v13";
            index = {
              prefix = "index_";
              period = "24h";
            };
          }
        ];

        limits_config = {
          retention_period = "720h";
          reject_old_samples = true;
          reject_old_samples_max_age = "720h";
          deletion_mode = "filter-and-delete";
          max_query_series = 5000;
          max_query_parallelism = 4;
          tsdb_max_query_parallelism = 8;
        };

        compactor = {
          working_directory = "${dataDir}/compactor";
          compaction_interval = "10m";
          retention_enabled = true;
          retention_delete_delay = "2h";
          delete_request_store = "filesystem";
          delete_request_store_db_type = "sqlite";
          delete_request_cancel_period = "10m";
        };

        analytics.reporting_enabled = false;
      };
    };

    systemd.services.loki = mkMerge [
      waitForNetwork
      {
        serviceConfig = {
          MemoryHigh = "1536M";
          MemoryMax = "2G";
          MemorySwapMax = 0;
        };
      }
    ];

    ${namespace}.services.storage.impermanence.folders = [
      (mkPersistDir config "loki" dataDir "700")
    ];
  };
}
