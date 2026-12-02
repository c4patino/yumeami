{
  pkgs,
  inputs,
  ...
}:
inputs.devenv.lib.mkShell {
  inherit inputs pkgs;

  modules = [
    ({pkgs, ...}: {
      languages = {
        lua.enable = true;
        nix.enable = true;
      };

      packages = with pkgs; [
        alejandra
        nix-prefetch-scripts
        prettier
        stylua
        taplo
        yaml-language-server
      ];
    })
  ];
}
