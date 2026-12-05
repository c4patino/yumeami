{...}: final: prev: {
  apache_exporter = final.callPackage ./package.nix {};
}
