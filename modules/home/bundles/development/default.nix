{
  config,
  lib,
  namespace,
  pkgs,
  ...
}: let
  inherit (lib) mkEnableOption mkIf;
  inherit (lib.${namespace}) enabled getAttrByNamespace mkOptionsWithNamespace;
  base = "${namespace}.bundles.development";
  cfg = getAttrByNamespace config base;
in {
  options = mkOptionsWithNamespace base {
    enable = mkEnableOption "development bundle";
  };

  config = mkIf cfg.enable {
    home = {
      packages = with pkgs; [
        claude-code
        devenv
        mprocs
        terraform
        tokei
      ];

      sessionVariables = {
        CLAUDE_CONFIG_DIR = "${config.xdg.configHome}/claude";
      };
    };

    ${namespace} = {
      cli.dev = {
        direnv = enabled;
        forgejo = enabled;
        gh = enabled;
        git = enabled;
        harlequin = enabled;
        lazygit = enabled;
        opencode = enabled;
        openspec = enabled;
        tuicr = enabled;
      };
    };
  };
}
