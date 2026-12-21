{
  config,
  lib,
  namespace,
  pkgs,
  ...
}: let
  inherit (lib) mkIf;
  inherit (lib.${namespace}) getAttrByNamespace;
  base = "${namespace}.services.networking.tailscale";
  cfg = getAttrByNamespace config base;

  tailscaleOnline = pkgs.writeShellScriptBin "tailscale-online" ''
    set -euo pipefail

    for _ in {1..120}; do
      if ${config.services.tailscale.package}/bin/tailscale status --peers=false --json 2>/dev/null \
        | ${pkgs.jq}/bin/jq -e '.BackendState == "Running" and (.Self.TailscaleIPs | length > 0)' >/dev/null; then
        exit 0
      fi

      sleep 1
    done

    echo "Tailscale did not come online within 120s"
    exit 1
  '';
in {
  config = mkIf cfg.enable {
    systemd.services.tailscale-online = {
      description = "Wait for Tailscale to be online";
      after = ["tailscaled.service"];
      requires = ["tailscaled.service"];
      wantedBy = ["multi-user.target"];

      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
        ExecStart = "${tailscaleOnline}/bin/tailscale-online";
      };
    };
  };
}
