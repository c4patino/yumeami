{
  config,
  lib,
  namespace,
  ...
}: let
  inherit (lib) mkIf;
  inherit (lib.${namespace}) getAttrByNamespace;
  base = "${namespace}.desktop.env.hyprland";
  cfg = getAttrByNamespace config base;
in {
  config = mkIf cfg.enable {
    wayland.windowManager.hyprland.settings = {
      window_rule = [
        {
          name = "suppress maximize";
          match = {
            class = ".*";
          };
          suppress_event = "maximize";
        }
      ];
      on = {
        _args = [
          "workspace.created"
          (lib.generators.mkLuaInline ''
            function(workspace)
              if workspace.addressable_name ~= "special:magic" or not workspace.is_empty then
                return
              end

              hl.exec_cmd("kitty", {
                workspace = workspace.addressable_name .. " silent",
              })
            end
          '')
        ];
      };
    };
  };
}
