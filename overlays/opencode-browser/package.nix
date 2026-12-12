{
  lib,
  stdenvNoCC,
  fetchurl,
}:
stdenvNoCC.mkDerivation rec {
  pname = "opencode-browse";
  version = "0.4.0";

  src =
    {
      x86_64-linux = fetchurl {
        url = "https://registry.npmjs.org/@opencode/browse-linux-x64/-/browse-linux-x64-${version}.tgz";
        hash = "sha256-f5tCZqhUKBFMmkBffFPqsVnyxZMMgW+/279aj51SGYY=";
      };
      aarch64-linux = fetchurl {
        url = "https://registry.npmjs.org/@opencode/browse-linux-arm64/-/browse-linux-arm64-${version}.tgz";
        hash = "sha256-CVZS+TJbaQEUQbDWGzMEYrp170jKNDdCI0Y2/dw4YZI=";
      };
      x86_64-darwin = fetchurl {
        url = "https://registry.npmjs.org/@opencode/browse-darwin-x64/-/browse-darwin-x64-${version}.tgz";
        hash = "sha256-67hvgbEGSwCC/6ZaRgbdz4a26eLlKog7orst0jW5hzI=";
      };
      aarch64-darwin = fetchurl {
        url = "https://registry.npmjs.org/@opencode/browse-darwin-arm64/-/browse-darwin-arm64-${version}.tgz";
        hash = "sha256-ccyb43WD8KYodZvcEZ91NOEOAQZxtHRJ375KwAsUzSA=";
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
