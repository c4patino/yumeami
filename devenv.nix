{pkgs, ...}: {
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

  git-hooks.hooks = {
    nix-fmt = {
      enable = true;
      pass_filenames = true;
      name = "nix fmt";
      entry = "nix fmt --";
    };
  };
}
