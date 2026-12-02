{
  lib,
  stdenvNoCC,
  fetchurl,
}:
stdenvNoCC.mkDerivation rec {
  pname = "opencode-browser";
  version = "0.1.5";

  src =
    {
      x86_64-linux = fetchurl {
        url = "https://registry.npmjs.org/@opencode/browse-linux-x64/-/browse-linux-x64-${version}.tgz";
        hash = "sha256-i6c/FjIqQlRMrTqXSQv9FJV7l7EItY9DkT5soIijzdc=";
      };
      aarch64-linux = fetchurl {
        url = "https://registry.npmjs.org/@opencode/browse-linux-arm64/-/browse-linux-arm64-${version}.tgz";
        hash = "sha256-C1UOi2YjmUqUe8mYcEtLxeeW4wcyPeX5R81KvXx9fas=";
      };
      x86_64-darwin = fetchurl {
        url = "https://registry.npmjs.org/@opencode/browse-darwin-x64/-/browse-darwin-x64-${version}.tgz";
        hash = "sha256-/PiaQKnbNIYY7cqRT+hLooS0jH7PWCmeF0gFYHJjtYk=";
      };
      aarch64-darwin = fetchurl {
        url = "https://registry.npmjs.org/@opencode/browse-darwin-arm64/-/browse-darwin-arm64-${version}.tgz";
        hash = "sha256-1jsw2bidBQcKMxDS2AQ14Gq5zDUha4AazGj5aeFCAr8=";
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
