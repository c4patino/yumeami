{
  pkgs,
  mkShell,
}:
mkShell {
  buildInputs = with pkgs; [
    lua
  ];

  packages = with pkgs; [
    alejandra
    nix-prefetch-scripts
    prettier
    stylua
    taplo
    yaml-language-server
  ];
}
