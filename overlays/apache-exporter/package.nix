{
  lib,
  fetchFromGitHub,
  buildGoModule,
}: let
in
  buildGoModule rec {
    pname = "apache_exporter";
    version = "1.1.3";

    src = fetchFromGitHub {
      owner = "Lusitaniae";
      repo = "apache_exporter";
      rev = "v${version}";
      hash = "sha256-XhhQA65TA5FRbZLb5CKhpdU8zS69J08i95I+5uFs82A=";
    };

    vendorHash = "sha256-+TxDc9VRytgn8UiBg8CI3+TuHgV2w//ISQnRAmadpdg=";

    doCheck = false;

    meta = {
      description = "Prometheus exporter for Apache HTTP servers";
      homepage = "https://github.com/Lusitaniae/apache_exporter";
      changelog = "https://github.com/Lusitaniae/apache_exporter/releases/tag/v${version}";
      license = lib.licenses.asl20;
      platforms = lib.platforms.linux;
      mainProgram = "apache_exporter";
      maintainers = with lib.maintainers; [c4patino];
    };
  }
