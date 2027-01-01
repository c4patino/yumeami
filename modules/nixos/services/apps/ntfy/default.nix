{
  config,
  lib,
  namespace,
  ...
}: let
  inherit (lib) mkIf mkMerge;
  inherit (lib.${namespace}) getAttrByNamespace hostHasService resolveServicePort waitForNetwork;
  inherit (config.networking) hostName;

  networkCfg = getAttrByNamespace config "${namespace}.services.networking";

  isEnabled = hostHasService networkCfg.registry hostName "ntfy";
  port = resolveServicePort networkCfg.registry "ntfy" 5201;
in {
  config = mkIf isEnabled {
    services.ntfy-sh = {
      enable = true;

      environmentFile = config.sops.secrets."environment-file/ntfy".path;

      settings = lib.mkForce {
        base-url = "http://ntfy.yumeami.sh";
        behind-proxy = true;
        listen-http = ":${toString port}";

        upstream-base-url = "https://ntfy.sh";

        attachment-cache-dir = "/var/lib/ntfy-sh/attachments";

        auth-default-access = "deny-all";
        enable-login = true;
        require-login = true;

        auth-users = [
          "admin:$2b$10$Y0DfYjZ2uETxbNrexGvVF.LE3fBpJ.GBszccUGPqZAVQt9/bFsLR2:admin"
          "autobrr:$2b$10$Juz/FMxnIkDZz3RFirS7beuNo.H6YxY74ZWy2C6Fdle/r0TYbRIe.:user"
          "keitai:$2b$10$A1V0qHSQFZ0gU7COkZzeIOMd1NGxwa6JIBqTq/8dECz4MyyCL39V6:user"
          "prometheus:$2b$10$qwezF5/GwNqjzzUXPGIqrOvkBncjXHAeXJlhkdR6uPWss4ZpIL3Ey:user"
          "seerr:$2b$10$cv9DGn6TO62Gi99XYLpVEea8lnIPxB7jwFJwvtWiHQOJ57as0DqOi:user"
          "uptime-kuma:$2b$10$VwXFNTRxUbZKch7fFJAtsu.zdulpqHnxKBsvrotX8.7DmQPnyna12:user"
        ];

        auth-access = [
          "autobrr:autobrr:write"
          "keitai:*:read-only"
          "prometheus:prometheus:write"
          "seerr:seerr:write"
          "uptime-kuma:uptime_kuma:write"
        ];
      };
    };

    systemd.services.ntfy-sh = mkMerge [
      waitForNetwork
      {
        serviceConfig = {
          Restart = "on-failure";
          RestartSec = "1s";
        };
      }
    ];

    sops.secrets."environment-file/ntfy" = {
      restartUnits = ["ntfy-sh.service"];
    };
  };
}
