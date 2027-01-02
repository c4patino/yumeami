{
  config,
  lib,
  namespace,
  pkgs,
  ...
}: let
  inherit (lib) mkAfter mkBefore mkForce mkIf mkMerge optional optionalString;
  inherit (lib.${namespace}) getAttrByNamespace hostHasService mapTargetIP mkPersistDir resolveServiceEntries resolveServicePort waitForNetwork;
  inherit (config.users) users;
  inherit (config.networking) hostName;

  networkCfg = getAttrByNamespace config "${namespace}.services.networking";
  registry = networkCfg.registry;

  isEnabled = hostHasService registry hostName "alloy";
  port = resolveServicePort registry "alloy" 12345;

  loki = builtins.head (resolveServiceEntries "loki" registry);
  lokiUrl = "http://${mapTargetIP networkCfg.devices loki.host hostName}:${toString loki.port}/loki/api/v1/push";

  httpd = config.services.httpd;

  httpdLogDir = {
    directory = httpd.logDir;
    user = httpd.user;
    group = users.alloy.group;
    mode = "750";
  };

  httpdConfig = ''
    local.file_match "httpd" {
      path_targets = [{
        "__path__" = "${httpd.logDir}/*.log",
        "host"     = "${hostName}",
        "job"      = "httpd",
      }]
    }

    discovery.relabel "httpd" {
      targets = local.file_match.httpd.targets

      rule {
        source_labels = ["__path__"]
        regex         = ".*/(access|error)(-.+)?\\.log"
        target_label  = "log"
        replacement   = "$1"
      }

      rule {
        source_labels = ["__path__"]
        regex         = ".*/(?:access|error)-(.+)\\.log"
        target_label  = "vhost"
        replacement   = "$1"
      }
    }

    loki.source.file "httpd" {
      targets    = discovery.relabel.httpd.output
      forward_to = [loki.process.httpd.receiver]
    }

    loki.process "httpd" {
      stage.match {
        selector = "{log=\"access\"}"

        stage.regex {
          expression = "^\\S+ \\S+ \\S+ \\[(?P<time>[^\\]]+)\\]"
        }

        stage.timestamp {
          source = "time"
          format = "02/Jan/2006:15:04:05 -0700"
        }
      }

      stage.match {
        selector = "{log=\"error\"}"

        stage.regex {
          expression = "^\\[(?P<time>[^\\]]+)\\]"
        }

        stage.timestamp {
          source   = "time"
          format   = "Mon Jan 02 15:04:05.000000 2006"
          location = "${config.time.timeZone}"
        }
      }

      forward_to = [loki.write.default.receiver]
    }
  '';

  configFile = pkgs.writeText "config.alloy" ''
    loki.write "default" {
      endpoint {
        url                 = "${lokiUrl}"
        max_backoff_period  = "1m"
        max_backoff_retries = 0
      }

      wal {
        enabled         = true
        max_segment_age = "24h"
      }
    }

    loki.relabel "journal" {
      forward_to = []

      rule {
        source_labels = ["__journal__systemd_unit"]
        target_label  = "unit"
      }

      rule {
        source_labels = ["__journal_priority_keyword"]
        target_label  = "level"
      }
    }

    loki.source.journal "default" {
      max_age       = "12h"
      relabel_rules = loki.relabel.journal.rules
      labels        = {
        host = "${hostName}",
        job  = "systemd-journal",
      }
      forward_to    = [loki.process.journal.receiver]
    }

    loki.process "journal" {
      stage.match {
        selector            = "{unit=\"blocky.service\"} |= \"queryLog:\""
        action              = "drop"
        drop_counter_reason = "blocky_query_log"
      }

      forward_to = [loki.write.default.receiver]
    }

    ${optionalString httpd.enable httpdConfig}
  '';
in {
  config = mkIf isEnabled {
    services.alloy = {
      enable = true;
      configPath = configFile;
      extraFlags = [
        "--server.http.listen-addr=0.0.0.0:${toString port}"
        "--disable-reporting"
        "--stability.level=experimental"
      ];
    };

    systemd.services.alloy = mkMerge [
      waitForNetwork
      {
        serviceConfig = {
          DynamicUser = mkForce false;
          User = users.alloy.name;
          Group = users.alloy.group;
        };
      }
    ];

    users = {
      users.alloy = {
        isSystemUser = true;
        group = "alloy";
        extraGroups = ["systemd-journal"];
      };

      groups.alloy = {};

      users.${httpd.user} = mkIf httpd.enable {
        extraGroups = [users.alloy.group];
      };
    };

    ${namespace}.services.storage.impermanence.folders =
      [
        (mkPersistDir config "alloy" "/var/lib/alloy" "700")
      ]
      ++ optional httpd.enable httpdLogDir;

    systemd.tmpfiles.rules = mkIf httpd.enable (mkMerge [
      (mkBefore ["d '${httpdLogDir.directory}' 0${httpdLogDir.mode} ${httpdLogDir.user} ${httpdLogDir.group}"])
      (mkAfter ["Z '${httpdLogDir.directory}' - ${httpdLogDir.user} ${httpdLogDir.group}"])
    ]);
  };
}
