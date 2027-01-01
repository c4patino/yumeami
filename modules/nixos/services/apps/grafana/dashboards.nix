{
  config,
  lib,
  namespace,
  pkgs,
  ...
}: let
  inherit (lib) mkIf;
  inherit (lib.${namespace}) getAttrByNamespace hostHasService;
  inherit (config.networking) hostName;

  networkCfg = getAttrByNamespace config "${namespace}.services.networking";

  isEnabled = hostHasService networkCfg.registry hostName "grafana";

  dashboards = [
    {
      name = "node-exporter";
      id = 1860;
      revision = 46;
      hash = "sha256-5Y3cXcU11MkB+U2pZIvD49Wue2946Y4YW86LKJlhzqM=";
    }
    {
      name = "blocky";
      id = 13768;
      revision = 8;
      hash = "sha256-gwPOcnVC7BXTlhOCRvENAXZfGdQGVCPEUrLCl4ASkVE=";
    }
    {
      name = "apache";
      id = 3894;
      revision = 8;
      hash = "sha256-gm2bZ12bVf4EqSj84U3Ls6Aqw0fcUcNsLl966F+BmsQ=";
    }
    {
      name = "postgres";
      id = 14114;
      revision = 1;
      hash = "sha256-X5BhT3rG7rttfbt4TaWNHvZgL+fD6xNaowVaNK1oYEI=";
    }
    {
      name = "alertmanager";
      id = 9578;
      revision = 4;
      hash = "sha256-/scCKBKqTjRKKImIrEYLBKGweOUnkx+QsD5yLfdXW5o=";
    }
  ];

  mkDashboard = dashboard:
    pkgs.runCommand "grafana-dashboard-${dashboard.name}.json" {
      nativeBuildInputs = [pkgs.jq];
      src = pkgs.fetchurl {
        url = "https://grafana.com/api/dashboards/${toString dashboard.id}/revisions/${toString dashboard.revision}/download";
        inherit (dashboard) hash;
      };
    } ''
      jq '
        walk(
          if type == "string" then gsub("\\$\\{DS_[A-Z_]+\\}"; "prometheus")
          elif type == "array" then map(select(type != "object" or .type != "canvas"))
          else . end
        )
        | .templating.list |= map(select(.name != "blocky_url"))
        | del(.__inputs, .__requires, .id)
      ' "$src" > "$out"
    '';

  dashboardDir = pkgs.linkFarm "grafana-dashboards" (
    dashboards
    |> map (dashboard: {
      name = "${dashboard.name}.json";
      path = mkDashboard dashboard;
    })
  );
in {
  config = mkIf isEnabled {
    services.grafana.provision.dashboards.settings = {
      apiVersion = 1;
      providers = [
        {
          name = "community";
          folder = "Community";
          type = "file";
          disableDeletion = true;
          allowUiUpdates = false;
          options.path = dashboardDir;
        }
      ];
    };
  };
}
