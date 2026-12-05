{
  lib,
  fetchFromGitHub,
  buildGoModule,
}: let
  goSrc = fetchFromGitHub {
    owner = "Lusitaniae";
    repo = "apache_exporter";
    rev = "ec3720f9fea0be9b1f85ed40c1c4c5b493c1784f";
    hash = "sha256-XhhQA65TA5FRbZLb5CKhpdU8zS69J08i95I+5uFs82A=";
  };
in
  buildGoModule rec {
    pname = "apache_exporter";
    version = "1.1.3";

    src = goSrc;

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
