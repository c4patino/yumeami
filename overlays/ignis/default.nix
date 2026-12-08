{...}: final: prev: let
  # NOTE: ignis 0.9.1's shim is built against Obsidian 1.15.1 and hangs on
  # startup IPC channels introduced in 1.13.x. Keep the system `obsidian`
  # package at the latest and only override the copy ignis uses.
  srcs = {
    x86_64-linux = final.fetchurl {
      url = "https://github.com/obsidianmd/obsidian-releases/releases/download/v1.15.1/obsidian-1.15.1.tar.gz";
      hash = "sha256-CQdPBjXs82YwfYCND+wGwBqHoLzGbabTQSbO7ODrhRk=";
    };
    aarch64-linux = final.fetchurl {
      url = "https://github.com/obsidianmd/obsidian-releases/releases/download/v1.15.1/obsidian-1.15.1-arm64.tar.gz";
      hash = "sha256-rMIZ5X4mMMSTbnZVEmVytiFn6gLC5m+MJclIrQcrTnA=";
    };
  };
in {
  ignis = final.callPackage ./package.nix {
    obsidian = prev.obsidian.overrideAttrs (old: {
      version = "1.15.1";
      src = srcs.${prev.stdenv.hostPlatform.system};
    });
  };
}
