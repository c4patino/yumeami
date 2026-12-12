{
  lib,
  fetchzip,
  stdenvNoCC,
}:
stdenvNoCC.mkDerivation rec {
  pname = "qui";
  version = "1.38.0";

  src =
    {
      x86_64-linux = fetchzip {
        url = "https://github.com/autobrr/qui/releases/download/v${version}/qui_${version}_linux_x86_64.tar.gz";
        hash = "sha256-fth7cgthqOoJ9KMxXdx7eN2mXBmBHC3rytWaOTBcT4g=";
        stripRoot = false;
      };
      aarch64-linux = fetchzip {
        url = "https://github.com/autobrr/qui/releases/download/v${version}/qui_${version}_linux_arm64.tar.gz";
        hash = "sha256-qDB1smCdAn0cK7NjCu0iBnjqGTCviUguuYUZkJ6s36c=";
        stripRoot = false;
      };
      x86_64-darwin = fetchzip {
        url = "https://github.com/autobrr/qui/releases/download/v${version}/qui_${version}_darwin_x86_64.tar.gz";
        hash = "sha256-EzKsPQIotgE191J9u8ROZbRzWG0cdf0uWlj16LwGjF4=";
        stripRoot = false;
      };
      aarch64-darwin = fetchzip {
        url = "https://github.com/autobrr/qui/releases/download/v${version}/qui_${version}_darwin_arm64.tar.gz";
        hash = "sha256-GP9IXm0TwZcvbwdCTnC3eG23o/9u+4R4JQnAwP/Fbvo=";
        stripRoot = false;
      };
    }.${
      stdenvNoCC.hostPlatform.system
    }
    or (throw "Unsupported system: ${stdenvNoCC.hostPlatform.system}");

  installPhase = ''
    runHook preInstall

    install -Dm755 qui $out/bin/qui
    install -Dm644 README.md $out/share/doc/qui/README.md
    install -Dm644 LICENSE $out/share/licenses/qui/LICENSE
    install -Dm644 THIRD_PARTY_NOTICES $out/share/licenses/qui/THIRD_PARTY_NOTICES

    runHook postInstall
  '';

  meta = {
    description = "Modern alternative webUI for qBittorrent, with multi-instance support";
    homepage = "https://github.com/autobrr/qui";
    changelog = "https://github.com/autobrr/qui/releases/tag/v${version}";
    license = lib.licenses.gpl2Plus;
    sourceProvenance = with lib.sourceTypes; [binaryNativeCode];
    mainProgram = "qui";
    platforms = ["x86_64-linux" "aarch64-linux" "x86_64-darwin" "aarch64-darwin"];
    maintainers = with lib.maintainers; [
      c4patino
    ];
  };
}
