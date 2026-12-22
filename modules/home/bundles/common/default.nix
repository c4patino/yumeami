{
  config,
  host,
  inputs,
  lib,
  namespace,
  pkgs,
  ...
}: let
  inherit (lib) flatten listToAttrs mkEnableOption mkIf mkMerge types;
  inherit (lib.${namespace}) enabled getAttrByNamespace mkOpt mkOptionsWithNamespace;
  base = "${namespace}.bundles.common";
  cfg = getAttrByNamespace config base;
in {
  options = with types;
    mkOptionsWithNamespace base {
      enable = mkEnableOption "common bundle";

      path = mkOpt str "${config.home.homeDirectory}/dotfiles" "Location of the checkout of this repository.";
      dotfilesPath = mkOpt str "${cfg.path}/inputs/dotfiles" "Location of the dotfiles submodule checkout, for files read at activation.";
      cryptPath = mkOpt str "${cfg.path}/secrets/crypt" "Location of the git-crypt secrets inside the checkout, for files read at activation.";
      sopsPath = mkOpt str "${inputs.self}/secrets/sops" "Location of the sops files in the flake source, so they match the deployed revision.";
    };

  config = mkIf cfg.enable {
    ${namespace} = {
      cli = {
        access = {
          crypt = enabled;
          ssh = enabled;
        };

        metrics.btop = enabled;
      };
    };

    home = {
      packages = with pkgs; [
        curl
        wget
        zip
        unzip
      ];

      file = let
        inherit (cfg) cryptPath;
      in {
        ".config/sops/age/keys.txt".source =
          "${cryptPath}/age/${host}/keys.txt"
          |> config.lib.file.mkOutOfStoreSymlink;
      };

      activation.ensureUserDirs = {
        after = ["writeBoundary"];
        before = [];
        data = ''
          mkdir -m 755 -p ~/Downloads
        '';
      };

      sessionVariables = {
        NH_FLAKE = cfg.path;
      };
    };

    sops.secrets = let
      inherit (config.snowfallorg) user;
      keyObj = extraAttrs: key: [
        {
          name = "gpg/${key}/private";
          value =
            {
              path = "${user.home.directory}/.gnupg/${key}.private.asc";
              mode = "0700";
            }
            // extraAttrs;
        }
        {
          name = "gpg/${key}/public";
          value =
            {
              path = "${user.home.directory}/.gnupg/${key}.public.asc";
              mode = "0700";
            }
            // extraAttrs;
        }
      ];

      emails =
        ["c4patino@gmail.com" "cpatino2@nebraska.edu" "cpatino8605@gmail.com" "cpatino@wustl.edu"]
        |> map (keyObj {})
        |> flatten;

      users =
        ["c4patino"]
        |> map (keyObj {sopsFile = "${cfg.sopsPath}/${host}.yaml";})
        |> flatten;
    in
      mkMerge [
        (
          (users ++ emails)
          |> listToAttrs
        )
        {
          "github/auth" = {
            path = "${user.home.directory}/.local/state/nh/github-token";
          };
        }
      ];

    programs.bash.initExtra = ''
      . "$HOME/.nix-profile/etc/profile.d/hm-session-vars.sh"
    '';
  };
}
