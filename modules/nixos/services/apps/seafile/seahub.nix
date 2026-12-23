{
  config,
  lib,
  namespace,
  pkgs,
  ...
}: let
  inherit (lib) mkForce mkIf mkMerge;
  inherit (lib.${namespace}) getAttrByNamespace hostHasService resolveDatabaseHost resolveDatabaseIP resolveServicePort waitForNetwork;
  inherit (config.networking) hostName;

  cfg = getAttrByNamespace config "${namespace}.services.apps.seafile";
  mariadbCfg = getAttrByNamespace config "${namespace}.services.storage.mariadb";
  networkCfg = getAttrByNamespace config "${namespace}.services.networking";

  mariadbHost = resolveDatabaseHost mariadbCfg.databases "seafile";
  mariadbIp = resolveDatabaseIP networkCfg.devices mariadbCfg.databases hostName "seafile";
  proxysqlPort = 5650;
  port = resolveServicePort networkCfg.registry "seafile" 8080;

  seahubSettings = pkgs.seahub.mkSettings {
    host = "seafile.yumeami.sh";
    port = port;
    fileServerPort = port + 1;
    seafRoot = cfg.root;
  };

  isEnabled = hostHasService networkCfg.registry hostName "seafile";

  # Apply seahub's raw upgrade SQL (scripts/upgrade/sql/<version>/mysql/*.sql)
  # for every release newer than the version passed as $1, oldest first. This
  # mirrors upstream's db_update_helper.py, which runs each statement and only
  # warns on failure; `mariadb --force` gives the same behaviour, so statements
  # that were already applied (e.g. by `manage.py migrate`) are skipped.
  upgradeSql = pkgs.writeShellScript "seahub-upgrade-sql" ''
    set -eu
    from="$1"
    sqlRoot=${pkgs.seahub}/scripts/upgrade/sql
    export MYSQL_PWD="$SEAFILE_MYSQL_DB_PASSWORD"

    for version in $(ls "$sqlRoot" | sort -V); do
      newest=$(printf '%s\n%s\n' "$from" "$version" | sort -V | tail -n1)
      if [ "$version" = "$from" ] || [ "$newest" != "$version" ]; then
        continue
      fi

      for sql in "$sqlRoot/$version"/mysql/*.sql; do
        [ -e "$sql" ] || continue
        case "$(basename "$sql" .sql)" in
          ccnet) db="$SEAFILE_MYSQL_DB_CCNET_DB_NAME" ;;
          seafile) db="$SEAFILE_MYSQL_DB_SEAFILE_DB_NAME" ;;
          seahub | seafevents) db="$SEAFILE_MYSQL_DB_SEAHUB_DB_NAME" ;;
          *) continue ;;
        esac

        echo "Applying seafile $version upgrade SQL $(basename "$sql") to $db"
        ${pkgs.mariadb.client}/bin/mariadb --force \
          --user="$SEAFILE_MYSQL_DB_USER" \
          --host="$SEAFILE_MYSQL_DB_HOST" \
          --port="$SEAFILE_MYSQL_DB_PORT" \
          --database="$db" < "$sql" \
          || echo "Some statements in $sql failed (usually already applied)" >&2
      done
    done
  '';
in {
  config = mkIf isEnabled {
    systemd.services.seahub = mkMerge [
      {
        description = "Seafile Server Web Frontend";

        wantedBy = ["seafile.target"];
        partOf = ["seafile.target"];
        after = ["seafile-server.service" "redis.service"];
        requires = ["seafile-server.service" "redis.service"];

        restartTriggers = [seahubSettings];

        environment = {
          DJANGO_SETTINGS_MODULE = "seahub.settings";
          CCNET_CONF_DIR = "${cfg.root}/ccnet";
          SEAFILE_CONF_DIR = "${cfg.root}/data";
          SEAFILE_CENTRAL_CONF_DIR = "${cfg.root}/conf";
          SEAFILE_RPC_PIPE_PATH = "/run/seafile";

          SEAHUB_LOG_DIR = "/var/log/seafile";

          SEAFILE_MYSQL_DB_HOST = mariadbIp;
          SEAFILE_MYSQL_DB_PORT = toString proxysqlPort;
          SEAFILE_MYSQL_DB_USER = "seafile";
          SEAFILE_MYSQL_DB_SEAFILE_DB_NAME = "seafile";
          SEAFILE_MYSQL_DB_CCNET_DB_NAME = "seafile-ccnet";
          SEAFILE_MYSQL_DB_SEAHUB_DB_NAME = "seafile-hub";

          REDIS_HOST = "127.0.0.1";
          REDIS_PORT = "6379";

          SEAFILE_SERVER_PROTOCOL = "https";
          SEAFILE_SERVER_HOSTNAME = "seafile.yumeami.sh";

          INIT_SEAFILE_ADMIN_EMAIL = "c4patino@gmail.com";
        };

        serviceConfig = let
          inherit (config.users.users) seafile;
        in {
          User = seafile.name;
          Group = seafile.group;
          StateDirectory = "seafile";
          LogsDirectory = "seafile";
          ExecStart = ''
            ${lib.getExe pkgs.seahub} \
            --name seahub \
            --workers 4 \
            --log-level=info \
            --preload \
            --timeout=1200 \
            --limit-request-line=8190 \
            --bind 127.0.0.1:8000 \
            --bind 0.0.0.0:${toString port}
          '';

          EnvironmentFile = config.sops.secrets."environment-file/seafile".path;
        };

        preStart = ''
          mkdir -p ${cfg.root}/seahub/media
          for m in `find ${pkgs.seahub}/media/ -maxdepth 1 -not -name "avatars"`; do
            ln -sf $m ${cfg.root}/seahub/media/
          done

          if [ ! -e "${cfg.root}/.seahubSecret" ]; then
              (
                umask 377 &&
                ${lib.getExe pkgs.seahub.python3} ${pkgs.seahub}/tools/secret_key_generator.py > ${cfg.root}/.seahubSecret
              )
          fi

          install -D -m 644 ${seahubSettings} ${cfg.root}/conf/seahub_settings.py

          if [ ! -f "${cfg.root}/seahub-setup" ]; then
              install -D -t ${cfg.root}/seahub/media/avatars/ ${pkgs.seahub}/media/avatars/default.png
              install -D -t ${cfg.root}/seahub/media/avatars/groups ${pkgs.seahub}/media/avatars/groups/default.png
              ${pkgs.seahub}/manage.py migrate
              echo "${pkgs.seahub.version}-mysql" > "${cfg.root}/seahub-setup"
          fi

          setupVersion=$(cut -d"-" -f1 "${cfg.root}/seahub-setup")
          if [ "$setupVersion" != "${pkgs.seahub.version}" ]; then
              ${pkgs.seahub}/manage.py migrate
              ${upgradeSql} "$setupVersion"
              echo "${pkgs.seahub.version}-mysql" > "${cfg.root}/seahub-setup"
          fi

          for _ in $(seq 1 150); do
              if [ -S /run/seafile/seafile.sock ]; then
                  break
              fi
              sleep 0.2
          done
          if [ ! -S /run/seafile/seafile.sock ]; then
              echo "seaf-server RPC pipe /run/seafile/seafile.sock did not become ready" >&2
              exit 1
          fi

          if [ -n "$INIT_SEAFILE_ADMIN_EMAIL" ] || [ -n "$INIT_SEAFILE_ADMIN_PASSWORD" ]; then
              if [ -z "$INIT_SEAFILE_ADMIN_EMAIL" ] || [ -z "$INIT_SEAFILE_ADMIN_PASSWORD" ]; then
                  echo "INIT_SEAFILE_ADMIN_EMAIL and INIT_SEAFILE_ADMIN_PASSWORD must be set together" >&2
                  exit 1
              fi
              (
                umask 077 &&
                ${lib.getExe pkgs.seahub.python3} -c 'import json, os; env = os.environ; json.dump({"email": env["INIT_SEAFILE_ADMIN_EMAIL"], "password": env["INIT_SEAFILE_ADMIN_PASSWORD"]}, open(os.path.join(env["SEAFILE_CENTRAL_CONF_DIR"], "admin.txt"), "w"))'
              )
          fi

          if ! ${lib.getExe' pkgs.seahub "seahub-check-init-admin"}; then
              rm -f ${cfg.root}/conf/admin.txt
              exit 1
          fi
          rm -f ${cfg.root}/conf/admin.txt
        '';
      }
      waitForNetwork
      (mkIf (mariadbHost == hostName) {
        after = ["mysql.service" "proxysql.service"];
        requires = ["mysql.service" "proxysql.service"];
        serviceConfig.RestartSec = mkForce "1s";
      })
    ];
  };
}
