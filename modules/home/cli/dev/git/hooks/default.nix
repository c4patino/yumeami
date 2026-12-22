{
  config,
  lib,
  namespace,
  ...
}: let
  inherit (lib) mapAttrs mkIf mkOption types;
  inherit (lib.${namespace}) getAttrByNamespace mkListOpt mkOptionsWithNamespace mkRequiredOpt;
  base = "${namespace}.cli.dev.git";
  cfg = getAttrByNamespace config base;
in {
  imports = [
    ./commit-msg.nix
  ];

  options = mkOptionsWithNamespace base {
    hooks = mkOption {
      type = with types;
        attrsOf (submodule {
          options = {
            events = mkListOpt str [] "Hook events to run the command for, such as commit-msg or pre-commit.";
            command = mkRequiredOpt (either package str) "Command git runs for each event.";
          };
        });
      default = {};
      description = ''
        Hooks that run in every repository, keyed by a friendly name. They are
        written as git's config-based hooks (hook.<name>.event and
        hook.<name>.command), which git runs before the repository's own hook in
        .git/hooks, so repository hooks and hook installers keep working.
      '';
    };
  };

  config = mkIf cfg.enable {
    programs.git.settings.hook =
      cfg.hooks
      |> mapAttrs (_: hook: {
        event = hook.events;
        command = toString hook.command;
      });
  };
}
