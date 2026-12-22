{
  lib,
  fetchFromGitHub,
  stdenvNoCC,
}:
stdenvNoCC.mkDerivation rec {
  pname = "humanizer-skill";
  version = "5.0.2";

  src = fetchFromGitHub {
    owner = "blader";
    repo = "humanizer";
    tag = "v${version}";
    hash = "sha256-LkiE6+WiOdE63mXAQ8EtwQYUcwnTrd+umYNxEWCXtfU=";
  };

  dontConfigure = true;
  dontBuild = true;

  # The skill is the root SKILL.md; the repo's skills/ copy is export-ignored
  # from the GitHub tarball.
  installPhase = ''
    runHook preInstall

    install -Dm444 SKILL.md $out/SKILL.md
    install -Dm444 LICENSE $out/LICENSE

    runHook postInstall
  '';

  meta = {
    description = "Agent skill that removes signs of AI-generated writing from text";
    homepage = "https://github.com/blader/humanizer";
    changelog = "https://github.com/blader/humanizer/releases/tag/v${version}";
    license = lib.licenses.mit;
    platforms = lib.platforms.all;
  };
}
