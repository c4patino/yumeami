{
  config,
  host,
  lib,
  namespace,
  ...
}: let
  inherit (lib) mkEnableOption mkIf;
  inherit (lib.${namespace}) getAttrByNamespace mkOptionsWithNamespace;
  base = "${namespace}.cli.access.ssh";
  cfg = getAttrByNamespace config base;
in {
  options = mkOptionsWithNamespace base {
    enable = mkEnableOption "ssh";
  };

  config = mkIf cfg.enable {
    programs.ssh = {
      enable = true;
      enableDefaultConfig = false;
      settings = {
        "*" = {
          AddKeysToAgent = "no";
          Compression = false;
          ControlMaster = "auto";
          ControlPath = "/tmp/ssh_%r@%h:%p-%n";
          ControlPersist = "2h";
          ForwardAgent = false;
          HashKnownHosts = false;
          ServerAliveCountMax = 3;
          ServerAliveInterval = 0;
          UserKnownHostsFile = "~/.ssh/known_hosts";
        };
        "github" = {
          HostName = "github.com";
          User = "git";
        };
        "github.com" = {
          ControlMaster = "no";
          ControlPath = "none";
          ControlPersist = "no";
        };
      };
    };

    sops.secrets = let
      inherit (config.snowfallorg) user;
    in {
      "ssh/${user.name}/private" = {
        path = "${user.home.directory}/.ssh/id_ed25519";
        sopsFile = "${config.${namespace}.bundles.common.sopsPath}/${host}.yaml";
      };
      "ssh/${user.name}/public" = {
        path = "${user.home.directory}/.ssh/id_ed25519.pub";
        sopsFile = "${config.${namespace}.bundles.common.sopsPath}/${host}.yaml";
      };
    };
  };
}
