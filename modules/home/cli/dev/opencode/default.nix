{
  config,
  lib,
  namespace,
  pkgs,
  inputs,
  ...
}: let
  inherit (lib) mkEnableOption mkIf;
  inherit (lib.${namespace}) getAttrByNamespace mkOptionsWithNamespace;
  base = "${namespace}.cli.dev.opencode";
  cfg = getAttrByNamespace config base;
in {
  options = mkOptionsWithNamespace base {
    enable = mkEnableOption "opencode";
  };

  config = mkIf cfg.enable {
    home = {
      packages = with pkgs; [
        opencode
        opencode-browser

        nodejs
      ];

      file = {
        ".config/opencode/opencode.json".source = inputs.dotfiles + "/.config/opencode/opencode.json";
        ".config/opencode/cli.json".source = inputs.dotfiles + "/.config/opencode/cli.json";
        ".config/opencode/agents".source = inputs.dotfiles + "/.config/opencode/agents";
        ".config/opencode/commands".source = inputs.dotfiles + "/.config/opencode/commands";
        ".config/opencode/themes".source = inputs.dotfiles + "/.config/opencode/themes";

        ".config/opencode/skills/branch".source = inputs.dotfiles + "/.config/opencode/skills/branch";
        ".config/opencode/skills/commit".source = inputs.dotfiles + "/.config/opencode/skills/commit";
        ".config/opencode/skills/devenv".source = inputs.dotfiles + "/.config/opencode/skills/devenv";
        ".config/opencode/skills/gh".source = "${pkgs.gh-skill}";
        ".config/opencode/skills/gh-stack".source = "${pkgs.gh-stack}/share/skills/gh-stack/gh-stack";
        ".config/opencode/skills/grill-me".source = inputs.dotfiles + "/.config/opencode/skills/grill-me";
        ".config/opencode/skills/humanize-writing".source = inputs.dotfiles + "/.config/opencode/skills/humanize-writing";
        ".config/opencode/skills/jira-cli".source = "${pkgs.jira-cli-skill}";
        ".config/opencode/skills/nixos".source = inputs.dotfiles + "/.config/opencode/skills/nixos";
        ".config/opencode/skills/nushell".source = "${pkgs.nu_scripts}/share/skills/nu_scripts/nushell";
        ".config/opencode/skills/pr".source = inputs.dotfiles + "/.config/opencode/skills/pr";
        ".config/opencode/skills/swe-multimodal-task-authoring".source =
          "${config.snowfallorg.user.home.directory}/dotfiles/secrets/crypt/opencode/skills/swe-multimodal-task-authoring"
          |> config.lib.file.mkOutOfStoreSymlink;
        ".config/opencode/skills/swe-multimodal-task-design".source =
          "${config.snowfallorg.user.home.directory}/dotfiles/secrets/crypt/opencode/skills/swe-multimodal-task-design"
          |> config.lib.file.mkOutOfStoreSymlink;
        ".config/opencode/skills/worktree".source = inputs.dotfiles + "/.config/opencode/skills/worktree";
      };
    };
  };
}
