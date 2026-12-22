{...}: final: prev: {
  nixos-skill = final.callPackage ./package.nix {};
}
