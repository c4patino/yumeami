{
  lib,
  stdenv,
  fetchurl,
}:
stdenv.mkDerivation rec {
  pname = "helix";
  version = "0.3.1";

  src =
    {
      x86_64-linux = fetchurl {
        url = "https://helix.micro1.ai/cli/releases/releases/${version}/stable/linux/x86_64/helix";
        hash = "sha256-Ap1yjTBILGPi4W051T9zglaICS8o4ZAT6A/RqPm+BV4=";
      };
      aarch64-linux = fetchurl {
        url = "https://helix.micro1.ai/cli/releases/releases/${version}/stable/linux/aarch64/helix";
        hash = "sha256-KZ/OdhaaJclEx0dDpzYeavxgBh7a/4Mquauzegv+2i8=";
      };
      x86_64-darwin = fetchurl {
        url = "https://helix.micro1.ai/cli/releases/releases/${version}/stable/macos/x86_64/helix";
        hash = "sha256-/NEuWgQvXyefPG8z7XGQxKzVRcnKTbSCDK81v19sWTE=";
      };
      aarch64-darwin = fetchurl {
        url = "https://helix.micro1.ai/cli/releases/releases/${version}/stable/macos/aarch64/helix";
        hash = "sha256-AqsTpcVQhgT+IC7ZxlfCZ0Va9Z+l09CwE6+Y73611ZI=";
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
