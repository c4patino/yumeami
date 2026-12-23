{
  lib,
  stdenvNoCC,
  fetchurl,
}:
stdenvNoCC.mkDerivation rec {
  pname = "opencode-browse";
  version = "0.5.1";

  src =
    {
      x86_64-linux = fetchurl {
        url = "https://registry.npmjs.org/@opencode/browse-linux-x64/-/browse-linux-x64-${version}.tgz";
        hash = "sha256-12ZDtZ0HF0k5QXFV1FCw88dOFAxv3X3I8RcuM+uL/ag=";
      };
      aarch64-linux = fetchurl {
        url = "https://registry.npmjs.org/@opencode/browse-linux-arm64/-/browse-linux-arm64-${version}.tgz";
        hash = "sha256-iLtQxz2A/jgLJzDTqkKxcH6Mf4Xien0WXF/eLPmPXqM=";
      };
      x86_64-darwin = fetchurl {
        url = "https://registry.npmjs.org/@opencode/browse-darwin-x64/-/browse-darwin-x64-${version}.tgz";
        hash = "sha256-P3HHu+JUegMF1HmgA/gsb9fzU65Y6HkRRXJgqdTSYXY=";
      };
      aarch64-darwin = fetchurl {
        url = "https://registry.npmjs.org/@opencode/browse-darwin-arm64/-/browse-darwin-arm64-${version}.tgz";
        hash = "sha256-UQ4dfUgkSbgG0X+0NAzgLbHIlk/Bvbncpw9XWYCWNF4=";
      };
    }.${
      stdenvNoCC.hostPlatform.system
    }
    or (throw "Unsupported system: ${stdenvNoCC.hostPlatform.system}");

  installPhase = ''
    runHook preInstall
    install -Dm755 bin/browse $out/bin/browse
    runHook postInstall
  '';

  meta = {
    description = "Lets your coding agent use your real Chrome-family browser through the browse extension";
    homepage = "https://opencode.ai/browse";
    license = lib.licenses.mit;
    sourceProvenance = with lib.sourceTypes; [binaryNativeCode];
    platforms = ["x86_64-linux" "aarch64-linux" "x86_64-darwin" "aarch64-darwin"];
    maintainers = ["c4patino"];
    mainProgram = "browse";
  };
}
