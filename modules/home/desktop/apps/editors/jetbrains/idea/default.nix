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
  base = "${namespace}.desktop.apps.editors.jetbrains.idea";
  cfg = getAttrByNamespace config base;
in {
  options = mkOptionsWithNamespace base {
    enable = mkEnableOption "IntelliJ IDEA";
  };

  config = mkIf cfg.enable {
    home = {
      packages = with pkgs; [intellij-idea];

      file.".ideavimrc" = {
        source = inputs.dotfiles + "/.ideavimrc";
      };
    };
  };
}
