{
  config,
  inputs,
  lib,
  namespace,
  pkgs,
  ...
}: let
  inherit (lib.${namespace}) enabled;
in {
  ${namespace}.cli = {
    access.ssh = enabled;

    dev = {
      git = enabled;
      lazygit = enabled;

      neovim = {
        enable = true;
        variant = "minimal";
      };

      zoxide = enabled;
      zsh = enabled;
    };

    media.yazi = enabled;
    metrics.btop = enabled;
  };

  home = {
    packages = with pkgs; [
      curl
      wget
      zip
      unzip
    ];

    file."dotfiles".source = inputs.self;
    sessionVariables.NH_FLAKE = config.${namespace}.bundles.common.path;

    stateVersion = "26.11";
  };

  programs.git.settings.safe.directory = [config.${namespace}.bundles.common.path];
}
