{
  lib,
  fetchFromGitHub,
  stdenvNoCC,
}:
stdenvNoCC.mkDerivation {
  pname = "nixos-skill";
  # Upstream publishes no releases and regenerates references/ from the NixOS
  # docs daily, so this tracks a commit: SKILL.md's metadata.version plus the
  # commit date.
  version = "0.2.0-unstable-2026-12-22";

  src = fetchFromGitHub {
    owner = "marceloeatworld";
    repo = "nixos-ai-skill";
    rev = "13f1527c0cb87220003c150e8a9154d86cbad8a3";
    hash = "sha256-XGKpRIc5xLnkFcj8U1shxRj7o7vWhqZXnAFbRiMNXjM=";
  };

  dontConfigure = true;
  dontBuild = true;

  # Only the skill itself, not the repo's install script, README, or CI.
  installPhase = ''
    runHook preInstall

    install -Dm444 SKILL.md $out/SKILL.md
    cp -r references $out/references

    runHook postInstall
  '';

  meta = {
    description = "Agent skill with auto-updated NixOS and Nix ecosystem documentation";
    homepage = "https://github.com/marceloeatworld/nixos-ai-skill";
    # The repository has no license.
    platforms = lib.platforms.all;
  };
}
