{
  lib,
  stdenv,
  fetchurl,
}:
stdenv.mkDerivation rec {
  pname = "helix";
  version = "0.6.1";

  src =
    {
      x86_64-linux = fetchurl {
        url = "https://helix.micro1.ai/cli/releases/releases/${version}/stable/linux/x86_64/helix";
        hash = "sha256-jTmb4rWPER7SLeEEeprgSX73PrLKEELOGuhxEbqIHcc=";
      };
      aarch64-linux = fetchurl {
        url = "https://helix.micro1.ai/cli/releases/releases/${version}/stable/linux/aarch64/helix";
        hash = "sha256-gwoJxH9TM8vZpOMRy1qP+2eH5uEeMXjk6VMrVMbhi0Q=";
      };
      x86_64-darwin = fetchurl {
        url = "https://helix.micro1.ai/cli/releases/releases/${version}/stable/macos/x86_64/helix";
        hash = "sha256-u/sDxxmdP4RJiWqqTDRgtlOp2N4NQt4YHxqlQ6MiAdY=";
      };
      aarch64-darwin = fetchurl {
        url = "https://helix.micro1.ai/cli/releases/releases/${version}/stable/macos/aarch64/helix";
        hash = "sha256-FiutCTe0ijshH6ZuhwjL4qeeOKsGFbIE/mTA5cj0yms=";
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
