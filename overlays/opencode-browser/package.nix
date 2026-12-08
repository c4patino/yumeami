{
  lib,
  stdenvNoCC,
  fetchurl,
}:
stdenvNoCC.mkDerivation rec {
  pname = "opencode-browser";
  version = "0.3.1";

  src =
    {
      x86_64-linux = fetchurl {
        url = "https://registry.npmjs.org/@opencode/browse-linux-x64/-/browse-linux-x64-${version}.tgz";
        hash = "sha256-s/aVens6jTyy58Bin5o0qWXHmqDTHvT5j87HB3wtGSU=";
      };
      aarch64-linux = fetchurl {
        url = "https://registry.npmjs.org/@opencode/browse-linux-arm64/-/browse-linux-arm64-${version}.tgz";
        hash = "sha256-8dzlWVf2oYVqdo4mHAsy4TOimQLgKBSZRotkbBxrmvU=";
      };
      x86_64-darwin = fetchurl {
        url = "https://registry.npmjs.org/@opencode/browse-darwin-x64/-/browse-darwin-x64-${version}.tgz";
        hash = "sha256-w/CU0p/2SU6R9L/O+jWOkSpxu1/3ymH/IE1rinWpkt0=";
      };
      aarch64-darwin = fetchurl {
        url = "https://registry.npmjs.org/@opencode/browse-darwin-arm64/-/browse-darwin-arm64-${version}.tgz";
        hash = "sha256-8MH9I1JI23j2Ac9SwanUn91ZrF8qgMJ6LIS5jh3wKtg=";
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
