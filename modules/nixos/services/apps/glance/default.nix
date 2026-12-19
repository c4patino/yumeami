{
  config,
  inputs,
  lib,
  namespace,
  ...
}: let
  inherit (lib) mkIf;
  inherit (lib.${namespace}) getAttrByNamespace hostHasService resolveServicePort waitForNetwork;
  inherit (config.networking) hostName;

  networkCfg = getAttrByNamespace config "${namespace}.services.networking";

  isEnabled = hostHasService networkCfg.registry hostName "dash";
  port = resolveServicePort networkCfg.registry "dash" 5150;
in {
  imports = [
    ./layout.nix
  ];

  config = mkIf isEnabled {
    services.glance = {
      enable = true;

      environmentFile = config.sops.secrets."environment-file/glance".path;

      settings = {
        server = {
          host = "0.0.0.0";
          port = port;
          proxied = true;
          assets-path = "/etc/glance/assets";
        };

        branding = {
          favicon-url = "/assets/favicon.svg";
          app-icon-url = "/assets/favicon.svg";
        };
      };
    };

    systemd.services.glance = waitForNetwork;

    environment.etc."glance/assets/favicon.svg" = {
      source = inputs.dotfiles + "/.assets/icons/favicon.svg";
      mode = "0755";
    };

    sops.secrets."environment-file/glance" = {
      restartUnits = ["glance.service"];
    };
  };
}
