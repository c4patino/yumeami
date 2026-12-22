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
        opencode-browse

        nodejs
      ];

      file = {
        ".config/opencode/opencode.json".source = inputs.dotfiles + "/.config/opencode/opencode.json";
        ".config/opencode/cli.json".source = inputs.dotfiles + "/.config/opencode/cli.json";
        ".config/opencode/agents".source = inputs.dotfiles + "/.config/opencode/agents";
        ".config/opencode/commands".source = inputs.dotfiles + "/.config/opencode/commands";
        ".config/opencode/themes".source = inputs.dotfiles + "/.config/opencode/themes";

        ".agents/skills/branch".source = inputs.dotfiles + "/.config/opencode/skills/branch";
        ".agents/skills/commit".source = inputs.dotfiles + "/.config/opencode/skills/commit";
        ".agents/skills/devenv".source = inputs.dotfiles + "/.config/opencode/skills/devenv";
        ".agents/skills/gh".source = "${pkgs.gh-skill}";
        ".agents/skills/gh-stack".source = "${pkgs.gh-stack}/share/skills/gh-stack/gh-stack";
        ".agents/skills/grill-me".source = "${pkgs.grill-me-skill}";
        ".agents/skills/grilling".source = "${pkgs.grilling-skill}";
        ".agents/skills/humanizer".source = "${pkgs.humanizer-skill}";
        ".agents/skills/jira-cli".source = "${pkgs.jira-cli-skill}";
        ".agents/skills/nixos".source = "${pkgs.nixos-skill}";
        ".agents/skills/nushell".source = "${pkgs.nu_scripts}/share/skills/nu_scripts/nushell";
        ".agents/skills/pr".source = inputs.dotfiles + "/.config/opencode/skills/pr";
        ".agents/skills/skill-creator".source = "${pkgs.skill-creator-skill}";
        ".agents/skills/swe-multimodal-task-authoring".source = "${inputs.self}/secrets/crypt/opencode/skills/swe-multimodal-task-authoring";
        ".agents/skills/swe-multimodal-task-design".source = "${inputs.self}/secrets/crypt/opencode/skills/swe-multimodal-task-design";
        ".agents/skills/worktree".source = inputs.dotfiles + "/.config/opencode/skills/worktree";
      };
    };
  };
}
