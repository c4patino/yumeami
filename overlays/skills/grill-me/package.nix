{
  lib,
  fetchFromGitHub,
  stdenvNoCC,
  skill,
  description,
}:
stdenvNoCC.mkDerivation rec {
  pname = "${skill}-skill";
  version = "1.3.2";

  src = fetchFromGitHub {
    owner = "mattpocock";
    repo = "skills";
    tag = "v${version}";
    hash = "sha256-ej0ATi0BWaAx+83dBwgCQxr9J2L2qEwKhUIeIRJ03Go=";
  };

  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall

    cp -r skills/productivity/${skill} $out
    install -Dm444 LICENSE $out/LICENSE

    runHook postInstall
  '';

  meta = {
    inherit description;
    homepage = "https://github.com/mattpocock/skills";
    changelog = "https://github.com/mattpocock/skills/releases/tag/v${version}";
    license = lib.licenses.mit;
    platforms = lib.platforms.all;
  };
}
