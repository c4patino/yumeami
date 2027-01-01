{
  config,
  lib,
  namespace,
  ...
}: let
  inherit (lib) mkIf;
  inherit (lib.${namespace}) enabled getAttrByNamespace;
  base = "${namespace}.bundles.homelab";
  cfg = getAttrByNamespace config base;
in {
  config = mkIf cfg.enable {
    ${namespace}.services.networking = {
      network-manager = enabled;
      openssh = enabled;
      tailscale = enabled;

      devices = {
        arisu = {
          ip = "100.117.106.23";
        };
        arisu-windows = {
          ip = "100.72.5.107";
        };
        kokoro = {
          ip = "100.69.45.111";
        };
        kokoro-windows = {
          ip = "100.115.3.6";
        };
        chibi = {
          ip = "100.101.224.25";
        };
        shiori = {
          ip = "100.127.93.17";
        };
        tobira = {
          ip = "100.107.215.117";
          gateway.enable = true;
        };
        tsuki = {
          ip = "100.71.23.30";
        };
        nas = {
          ip = "100.98.174.68";
        };
      };

      registry = {
        arisu = {
          ollama = {
            port = 11434;
            internal = true;
          };
        };

        chibi = {
          blocky = {
            port = 53;
          };
          unbound = {
            port = 54;
          };
          blocky-metrics = {
            port = 4000;
          };
          monitor = {
            port = 5200;
            internal = true;
          };
          ntfy = {
            port = 5201;
            public = true;
          };
          grafana = {
            port = 5500;
            internal = true;
          };
          prometheus = {
            port = 5501;
            internal = true;
          };
          alertmanager = {
            port = 5502;
            internal = true;
          };
          loki = {
            port = 5503;
          };

          node-exporter = {
            port = 9100;
          };
          alloy = {
            port = 12345;
          };
          apache-exporter = {
            port = 9117;
          };
        };

        tobira = {
          blocky = {
            port = 53;
          };
          unbound = {
            port = 54;
          };
          blocky-metrics = {
            port = 4000;
          };
          miasma = {
            port = 9999;
            internal = true;
            public = true;
          };

          node-exporter = {
            port = 9100;
          };
          alloy = {
            port = 12345;
          };
          apache-exporter = {
            port = 9117;
          };
        };

        tsuki = {
          asciinema = {
            port = 4000;
            public = true;
            websocket.enable = true;
          };
          dash = {
            port = 5150;
            internal = true;
          };
          git = {
            port = 5300;
            internal = true;
            public = true;
          };
          ignis = {
            port = 5125;
            internal = true;
            websocket = {
              enable = true;
              path = "";
            };
          };
          immich = {
            port = 2283;
            internal = true;
            websocket = {
              enable = true;
              path = "";
            };
          };
          jellyfin = {
            port = 8096;
            internal = true;
            public = true;
            websocket = {
              enable = true;
              path = "/socket";
            };
          };
          paste = {
            port = 5100;
            public = true;
          };
          seafile = {
            port = 5175;
            internal = true;
          };
          vault = {
            port = 5400;
            public = true;
          };
          woodpecker = {
            port = 5301;
            internal = true;
          };

          node-exporter = {
            port = 9100;
          };
          alloy = {
            port = 12345;
          };
          apache-exporter = {
            port = 9117;
          };
          postgres-exporter = {
            port = 9187;
          };
        };

        shiori = {
          blocky = {
            port = 53;
          };
          unbound = {
            port = 54;
          };
          blocky-metrics = {
            port = 4000;
          };
          seerr = {
            port = 5055;
            internal = true;
            public = true;
          };
          radarr = {
            port = 7878;
            internal = true;
          };
          sonarr = {
            port = 8989;
            internal = true;
          };
          lidarr = {
            port = 8686;
            internal = true;
          };
          bazarr = {
            port = 6767;
          };
          prowlarr = {
            port = 9696;
          };
          autobrr = {
            port = 7474;
          };
          qbittorrent = {
            port = 9000;
            internal = true;
          };

          node-exporter = {
            port = 9100;
          };
          alloy = {
            port = 12345;
          };
          apache-exporter = {
            port = 9117;
          };
          postgres-exporter = {
            port = 9187;
          };
        };
      };
    };
  };
}
