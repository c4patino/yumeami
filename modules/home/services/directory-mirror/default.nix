{
  config,
  lib,
  namespace,
  pkgs,
  ...
}: let
  inherit (lib) mapAttrs' mkEnableOption mkIf nameValuePair types;
  inherit (lib.${namespace}) getAttrByNamespace mkOpt mkOptionsWithNamespace;
  base = "${namespace}.services.directory-mirror";
  cfg = getAttrByNamespace config base;

  interval = "10m";
  idleSeconds = 60;
  excludes = [
    ".direnv/"
    ".devenv/"
    ".worktrees/"
    "node_modules/"
    "bin/"
    "obj/"
    "build/"
    "dist/"
  ];

  unitName = origin: let
    slug =
      origin
      |> lib.removeSuffix "/"
      |> baseNameOf
      |> builtins.replaceStrings [" "] ["-"];
    hash =
      origin
      |> builtins.hashString "sha256"
      |> builtins.substring 0 8;
  in "directory-mirror-${slug}-${hash}";

  mkSync = origin: target: let
    excludeArgs =
      excludes
      |> map (pattern: "--exclude=${lib.escapeShellArg pattern}")
      |> lib.concatStringsSep " ";
    excludeNames =
      excludes
      |> map (pattern: "-name ${lib.escapeShellArg (lib.removeSuffix "/" pattern)}")
      |> lib.concatStringsSep " -o ";
  in
    pkgs.writeShellApplication {
      name = "directory-mirror";
      runtimeInputs = [pkgs.rsync];
      text = ''
        src=${lib.escapeShellArg origin}
        dest=${lib.escapeShellArg target}

        if [ ! -d "$src" ] || [ -z "$(ls -A "$src")" ]; then
          echo "Refusing to sync: $src is missing or empty" >&2
          exit 1
        fi

        if [ ! -d "$(dirname "$dest")" ]; then
          echo "Refusing to sync: $(dirname "$dest") is not available" >&2
          exit 1
        fi

        changed_recently() {
          find "$src" \( ${excludeNames} \) -prune -o \
            -newermt "@$(( $(date +%s) - ${toString idleSeconds} ))" -print -quit | grep -q .
        }

        if changed_recently; then
          echo "Skipping sync: $src changed in the last ${toString idleSeconds}s" >&2
          exit 0
        fi

        rsync \
          --recursive \
          --no-links \
          --times \
          --no-perms \
          --no-owner \
          --no-group \
          --filter=':- .gitignore' \
          --partial \
          --delete-after \
          ${excludeArgs} \
          "$src/" "$dest/"
      '';
    };
in {
  options = mkOptionsWithNamespace base {
    enable = mkEnableOption "one-way directory mirrors";

    directories = mkOpt (types.attrsOf types.str) {} ''
      One-way mirrors, keyed by origin directory with the target directory as the value.
      The target is kept an exact copy of the origin, so files deleted from the origin are deleted from the target.
    '';
  };

  config = mkIf cfg.enable {
    systemd.user = {
      services =
        cfg.directories
        |> mapAttrs' (origin: target:
          nameValuePair (unitName origin) {
            Unit = {
              Description = "One-way mirror of ${origin} to ${target}";
              ConditionPathIsDirectory = origin;
            };

            Service = {
              Type = "oneshot";
              TimeoutStartSec = "infinity";
              ExecStart = "${lib.getExe' pkgs.util-linux "flock"} -n -E 0 %t/${unitName origin}.lock ${lib.getExe (mkSync origin target)}";
              Nice = 19;
              IOSchedulingClass = "idle";
              SuccessExitStatus = "24";
            };
          });

      timers =
        cfg.directories
        |> mapAttrs' (origin: target:
          nameValuePair (unitName origin) {
            Unit.Description = "Timer for the mirror of ${origin} to ${target}";

            Timer = {
              OnBootSec = "1m";
              OnUnitInactiveSec = interval;
            };

            Install.WantedBy = ["timers.target"];
          });
    };
  };
}
