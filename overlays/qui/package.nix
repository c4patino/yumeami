{
  lib,
  fetchzip,
  stdenvNoCC,
}:
stdenvNoCC.mkDerivation rec {
  pname = "qui";
  version = "1.37.0";

  src =
    {
      x86_64-linux = fetchzip {
        url = "https://github.com/autobrr/qui/releases/download/v${version}/qui_${version}_linux_x86_64.tar.gz";
        hash = "sha256-BTnqf8pPcO7b66QDv1qX/eOt2hIOCLNgR3tnEadVqlQ=";
        stripRoot = false;
      };
      aarch64-linux = fetchzip {
        url = "https://github.com/autobrr/qui/releases/download/v${version}/qui_${version}_linux_arm64.tar.gz";
        hash = "sha256-ANq3QhgtK9vAEhY2N6Wg4GCrK+ayI1zWY859G6pZEPk=";
        stripRoot = false;
      };
      x86_64-darwin = fetchzip {
        url = "https://github.com/autobrr/qui/releases/download/v${version}/qui_${version}_darwin_x86_64.tar.gz";
        hash = "sha256-+8OouVyz4x6wu+wKODw0grqPxM9+y8Lop7KX8AXn4l0=";
        stripRoot = false;
      };
      aarch64-darwin = fetchzip {
        url = "https://github.com/autobrr/qui/releases/download/v${version}/qui_${version}_darwin_arm64.tar.gz";
        hash = "sha256-1WZx6cVVJ5gHViMo5VxJM9ddPv/ju5EiHbfgbkvo5bM=";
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
