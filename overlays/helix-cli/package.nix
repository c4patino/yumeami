{
  lib,
  stdenv,
  fetchurl,
}:
stdenv.mkDerivation rec {
  pname = "helix";
  version = "0.5.0";

  src =
    {
      x86_64-linux = fetchurl {
        url = "https://helix.micro1.ai/cli/releases/releases/${version}/stable/linux/x86_64/helix";
        hash = "sha256-CZ4yU201ShgYK7ct49fY+8eWYY9QPLHFofEKR4+CQVA=";
      };
      aarch64-linux = fetchurl {
        url = "https://helix.micro1.ai/cli/releases/releases/${version}/stable/linux/aarch64/helix";
        hash = "sha256-315S2tNCOd9yvm87ojH86hMvETH7SjBTElcozk9k/1o=";
      };
      x86_64-darwin = fetchurl {
        url = "https://helix.micro1.ai/cli/releases/releases/${version}/stable/macos/x86_64/helix";
        hash = "sha256-wdEfmF65xeqMj+Bb0QM73WA//GaSDysDjtG6Znybdxc=";
      };
      aarch64-darwin = fetchurl {
        url = "https://helix.micro1.ai/cli/releases/releases/${version}/stable/macos/aarch64/helix";
        hash = "sha256-k2JIubapbP1ZM8p+Ii++sH7uV+axmbtHXu4ylAaZDZU=";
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
