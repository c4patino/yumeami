{
  config,
  lib,
  namespace,
  ...
}: let
  inherit (lib) mapAttrs' mapAttrsToList mkEnableOption mkForce mkIf mkMerge optional types;
  inherit (lib.${namespace}) getAttrByNamespace hostHasService mkListOpt mkOpt mkOptAttrset mkOptionsWithNamespace mkRequiredOpt waitForNetwork;
  inherit (config.sops) secrets;
  inherit (config.networking) hostName;
  base = "${namespace}.services.ci.forgejo-runner";
  cfg = getAttrByNamespace config base;
  nvdaCfg = getAttrByNamespace config "${namespace}.hardware.nvidia";
  networkCfg = getAttrByNamespace config "${namespace}.services.networking";
in {
  options = with types;
    mkOptionsWithNamespace base {
      enable = mkEnableOption "Forgejo self-hosted runner";
      capacity = mkOpt int 1 "Maximum number of concurrent jobs for the runner instance.";
      connections = mkOptAttrset (submodule {
        options = {
          url = mkOpt str "https://git.cpatino.com" "URL of the Forgejo instance.";
          uuid = mkRequiredOpt str "UUID of the registered Forgejo runner.";
          labels = mkListOpt str [
            "nixos-latest:docker://nixos/nix:latest"
            "ubuntu-latest:docker://ghcr.io/catthehacker/ubuntu:full-latest"
            "ubuntu-24.04:docker://ghcr.io/catthehacker/ubuntu:full-24.04"
            "ubuntu-slim:docker://ghcr.io/catthehacker/ubuntu:slim"
          ] "Set of labels to apply to the runner for this connection.";
        };
      }) {} "Definition of connections to enable to the device";
    };

  config = mkIf cfg.enable {
    services.forgejo-runner.instances.default = {
      enable = true;
      runtimes.docker = true;

      settings = {
        server.connections =
          cfg.connections
          |> mapAttrs' (name: conn: {
            inherit name;
            value = {
              url = conn.url;
              uuid = conn.uuid;
              labels = conn.labels ++ optional nvdaCfg.enable "gpu";
            };
          });

        runner = {
          capacity = cfg.capacity;
          envs.USER = "runner";
        };

        cache = {
          enabled = true;
          host = "172.17.0.1";
          proxy_port = 37323;
        };

        container = {
          docker_host = "automount";
          network = "bridge";
          options = "--device=/dev/net/tun:/dev/net/tun --cap-add=NET_ADMIN";
          privileged = false;
        };
      };

      secrets = {
        server.connections =
          cfg.connections
          |> mapAttrs' (name: _: {
            inherit name;
            value = {
              token_url = secrets."forgejo/runner/${name}".path;
            };
          });
      };
    };

    sops.secrets = let
      mkConnectionSecret = name: _: {
        "forgejo/runner/${name}" = {
          sopsFile = "${config.${namespace}.bundles.common.sopsPath}/${hostName}.yaml";
        };
      };
    in
      cfg.connections
      |> mapAttrsToList mkConnectionSecret
      |> mkMerge;

    networking.firewall.allowedTCPPorts = [37323];

    systemd.services.forgejo-runner-default = mkMerge [
      {
        environment = {
          DOCKER_HOST = mkForce "unix:///var/run/docker.sock";
        };
        serviceConfig = {
          SupplementaryGroups = ["docker" "podman"];
        };
      }
      (mkIf (hostHasService networkCfg.registry hostName "git") {
        requires = ["forgejo.service"];
        after = ["forgejo.service"];
      })
      waitForNetwork
    ];
  };
}
