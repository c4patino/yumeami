{
  config,
  lib,
  namespace,
  pkgs,
  ...
}: let
  inherit (lib) mkIf;
  inherit (lib.${namespace}) getAttrByNamespace;
  cfg = getAttrByNamespace config "${namespace}.cli.dev.git";
in {
  config = mkIf cfg.enable {
    ${namespace}.cli.dev.git.hooks.wrap-commit-msg = {
      events = ["commit-msg"];
      command = pkgs.writeShellScript "git-commit-msg" ''
        set -euo pipefail

        message_file="$1"
        text_width="''${GIT_COMMIT_TEXT_WIDTH:-72}"
        tmp_file="''${message_file}.tmp"

        # Format only the commit body. Preserve the subject, comments, and footers.
        ${pkgs.gawk}/bin/awk -v width="$text_width" '
          function flush() {
            if (paragraph != "") print wrap(paragraph)
            paragraph = ""
          }

          function wrap(text,    n, words, out, i, line) {
            n = split(text, words, /[[:space:]]+/)
            line = ""
            out = ""

            for (i = 1; i <= n; i++) {
              if (line == "") {
                line = words[i]
              } else if (length(line) + 1 + length(words[i]) <= width) {
                line = line " " words[i]
              } else {
                out = out (out == "" ? "" : "\n") line
                line = words[i]
              }
            }

            return out (out == "" || line == "" ? "" : "\n") line
          }

          BEGIN { line_number = 0; body = 0; footer = 0 }

          {
            line_number++

            if (substr($0, 1, 1) == "#") {
              flush()
              footer = 1
              print
              next
            }

            if (!body) {
              print
              if (line_number > 1 && $0 == "") body = 1
              next
            }

            if (footer) {
              print
              next
            }

            if ($0 ~ /^[A-Za-z0-9-]+:[[:space:]]*[^[:space:]]/) {
              flush()
              footer = 1
              print
              next
            }

            if ($0 == "") {
              flush()
              print
              next
            }

            if (paragraph == "") paragraph = $0
            else paragraph = paragraph " " $0
          }

          END { flush() }
        ' "$message_file" > "$tmp_file"

        mv "$tmp_file" "$message_file"
      '';
    };
  };
}
