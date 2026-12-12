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
        ".agents/skills/grill-me".source = inputs.dotfiles + "/.config/opencode/skills/grill-me";
        ".agents/skills/humanizer".source = inputs.dotfiles + "/.config/opencode/skills/humanizer";
        ".agents/skills/jira-cli".source = "${pkgs.jira-cli-skill}";
        ".agents/skills/nixos".source = inputs.dotfiles + "/.config/opencode/skills/nixos";
        ".agents/skills/nushell".source = "${pkgs.nu_scripts}/share/skills/nu_scripts/nushell";
        ".agents/skills/pr".source = inputs.dotfiles + "/.config/opencode/skills/pr";
        ".agents/skills/swe-multimodal-task-authoring".source =
          "${config.snowfallorg.user.home.directory}/dotfiles/secrets/crypt/opencode/skills/swe-multimodal-task-authoring"
          |> config.lib.file.mkOutOfStoreSymlink;
        ".agents/skills/swe-multimodal-task-design".source =
          "${config.snowfallorg.user.home.directory}/dotfiles/secrets/crypt/opencode/skills/swe-multimodal-task-design"
          |> config.lib.file.mkOutOfStoreSymlink;
        ".agents/skills/worktree".source = inputs.dotfiles + "/.config/opencode/skills/worktree";
      };
    };
  };
}
