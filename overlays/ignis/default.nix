{...}: final: prev: let
  # Single source of truth: the ignis git tag pins both the ignis version
  # and the Obsidian version its shim is built against, e.g.
  # "v0.9.1+obsidian.1.15.1". Bump `version` and update the two hashes
  # below; the Obsidian version is derived from the tag, never typed twice.
  version = "0.9.1";
  tag = "v${version}+obsidian.1.15.1";

  obsidianVersion = builtins.head (builtins.match "v[0-9.]+\\+obsidian\\.([0-9.]+)" tag);

  obsidian = {
    x86_64-linux = final.fetchurl {
      url = "https://github.com/obsidianmd/obsidian-releases/releases/download/v${obsidianVersion}/obsidian-${obsidianVersion}.tar.gz";
      hash = "sha256-CQdPBjXs82YwfYCND+wGwBqHoLzGbabTQSbO7ODrhRk=";
    };
    aarch64-linux = final.fetchurl {
      url = "https://github.com/obsidianmd/obsidian-releases/releases/download/v${obsidianVersion}/obsidian-${obsidianVersion}-arm64.tar.gz";
      hash = "sha256-rMIZ5X4mMMSTbnZVEmVytiFn6gLC5m+MJclIrQcrTnA=";
    };
  };
in {
  ignis = final.callPackage ./package.nix {
    inherit version tag;
    obsidian = prev.obsidian.overrideAttrs (old: {
      version = obsidianVersion;
      src = obsidian.${prev.stdenv.hostPlatform.system};
    });
  };
}
