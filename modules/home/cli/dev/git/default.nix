{
  config,
  lib,
  namespace,
  pkgs,
  ...
}: let
  inherit (lib) concatStringsSep mkDefault mkEnableOption mkIf mkOption types;
  inherit (lib.${namespace}) enabled getAttrByNamespace mkOptionsWithNamespace;
  base = "${namespace}.cli.dev.git";
  cfg = getAttrByNamespace config base;

  ignores = [
    ".agents/"
    ".devenv/"
    ".direnv/"
    ".git/"
    ".opencode/"
    ".pnpm-store/"
    ".venv/"

    ".env"
    ".env.local"
    ".envrc"
    "AGENTS.md"
  ];
in {
  imports = [
    ./mergiraf.nix
  ];

  options = mkOptionsWithNamespace base {
    enable = mkEnableOption "git";
    programmingIgnores = mkOption {
      type = types.listOf types.str;
      default = [];
      description = "Extra paths to ignore in repositories under ~/Programming.";
    };
  };

  config = mkIf cfg.enable {
    programs = {
      git = {
        inherit ignores;

        enable = true;
        lfs = enabled;

        settings = {
          core = {
            editor = "nvim";
            fileMode = false;
            hooksPath = "${config.home.homeDirectory}/.config/git/hooks";
            pager = "delta";
          };
          init.defaultBranch = "main";

          fetch.prune = true;
          pull.rebase = true;
          push.autoSetupRemote = true;

          maintenance.auto = true;
          rerere.enabled = true;

          commit.gpgsign = true;
          gpg.format = "ssh";

          delta = {
            dark = true;
            hyperlinks = true;
            line-numbers = true;
            navigate = true;
            side-by-side = true;
          };
          diff.colorMoved = "zebra";
          interactive.diffFilter = "delta --color-only";
          merge.conflictStyle = "zdiff3";

          user = {
            name = mkDefault "C4 Patino";
            email = mkDefault "c4patino@gmail.com";
            signingkey = mkDefault "~/.ssh/id_ed25519.pub";
          };
        };

        includes = [
          {
            condition = "gitdir:~/Programming/";
            contents = {
              core.excludesFile =
                pkgs.writeText "gitignore-programming"
                (concatStringsSep "\n" (ignores ++ ["/openspec/"] ++ cfg.programmingIgnores) + "\n");
            };
          }
          {
            condition = "gitdir:~/dotfiles/";
            contents = {
              core.excludesFile =
                pkgs.writeText "gitignore-dotfiles"
                (concatStringsSep "\n" (ignores ++ ["/openspec/"]) + "\n");
            };
          }
        ];
      };
    };

    home = {
      file = {
        ".config/git/hooks/commit-msg" = {
          source = import ./commit-msg.nix {inherit pkgs;};
          executable = true;
        };
      };

      packages = with pkgs; [
        delta
        git-absorb
        git-credential-manager
        mergiraf
      ];
    };
  };
}
