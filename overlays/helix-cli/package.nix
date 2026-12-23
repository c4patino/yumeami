{
  lib,
  stdenv,
  fetchurl,
}:
stdenv.mkDerivation rec {
  pname = "helix";
  version = "0.6.3";

  src =
    {
      x86_64-linux = fetchurl {
        url = "https://helix.micro1.ai/cli/releases/releases/${version}/stable/linux/x86_64/helix";
        hash = "sha256-Q+3bi9aUr6LeuTBm+XprvA41Ey2HjWMtt7AH2FNRksc=";
      };
      aarch64-linux = fetchurl {
        url = "https://helix.micro1.ai/cli/releases/releases/${version}/stable/linux/aarch64/helix";
        hash = "sha256-+OB06T3uTmZdtDVjdIQ58ur4HIPUmQ8QvIIpHIACPbg=";
      };
      x86_64-darwin = fetchurl {
        url = "https://helix.micro1.ai/cli/releases/releases/${version}/stable/macos/x86_64/helix";
        hash = "sha256-nlKAs+cKnJ0/1Rywd8ocy3PZXwInutBptDQ4hU9IDDU=";
      };
      aarch64-darwin = fetchurl {
        url = "https://helix.micro1.ai/cli/releases/releases/${version}/stable/macos/aarch64/helix";
        hash = "sha256-DoAqW3N7a6G6ycXLO3tQV55KL0FD0HQVEf8tGTxJq6I=";
      };
    }.${
      stdenv.hostPlatform.system
    }
    or (throw "Unsupported system: ${stdenv.hostPlatform.system}");

  # The artifact is the raw executable, not an archive.
  dontUnpack = true;

  installPhase = ''
    runHook preInstall
    install -Dm755 $src $out/bin/helix
    runHook postInstall
  '';

  meta = {
    description = "Helix CLI - Post-modern text editor command-line interface";
    homepage = "https://helix.micro1.ai/cli/";
    changelog = "https://helix.micro1.ai/cli/releases/";
    license = lib.licenses.mpl20;
    sourceProvenance = with lib.sourceTypes; [binaryNativeCode];
    platforms = ["x86_64-linux" "aarch64-linux" "x86_64-darwin" "aarch64-darwin"];
    maintainers = ["c4patino"];
    mainProgram = "helix";
  };
}
