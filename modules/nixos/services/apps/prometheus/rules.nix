{
  config,
  lib,
  namespace,
  ...
}: let
  inherit (lib) mkIf;
  inherit (lib.${namespace}) getAttrByNamespace hostHasService;
  inherit (config.networking) hostName;

  networkCfg = getAttrByNamespace config "${namespace}.services.networking";

  isEnabled = hostHasService networkCfg.registry hostName "prometheus";
in {
  config = mkIf isEnabled {
    services.prometheus.rules = [
      (builtins.toJSON {
        groups = [
          {
            name = "targets";
            rules = [
              {
                alert = "TargetDown";
                expr = "up == 0";
                for = "5m";
                labels.severity = "critical";
                annotations.summary = "{{ $labels.job }} on {{ $labels.host }} has not been scraped for 5 minutes";
              }
            ];
          }
          {
            name = "node";
            rules = [
              {
                alert = "FilesystemAlmostFull";
                expr = ''
                  max by (host, device) (node_filesystem_avail_bytes{fstype=~"zfs|ext4|xfs|btrfs|vfat"})
                    / max by (host, device) (node_filesystem_size_bytes{fstype=~"zfs|ext4|xfs|btrfs|vfat"})
                    < 0.10
                '';
                for = "15m";
                labels.severity = "warning";
                annotations.summary = "{{ $labels.device }} on {{ $labels.host }} has {{ $value | humanizePercentage }} space left";
              }
              {
                alert = "SystemdUnitFailed";
                expr = ''node_systemd_unit_state{state="failed"} == 1'';
                for = "5m";
                labels.severity = "warning";
                annotations.summary = "{{ $labels.name }} failed on {{ $labels.host }}";
              }
            ];
          }
          {
            name = "services";
            rules = [
              {
                alert = "ApacheDown";
                expr = "apache_up == 0";
                for = "5m";
                labels.severity = "critical";
                annotations.summary = "Apache on {{ $labels.host }} is not answering server-status";
              }
              {
                alert = "PostgresDown";
                expr = "pg_up == 0";
                for = "5m";
                labels.severity = "critical";
                annotations.summary = "PostgreSQL on {{ $labels.host }} is not accepting connections";
              }
            ];
          }
        ];
      })
    ];
  };
}
