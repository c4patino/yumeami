{
  config,
  host,
  inputs,
  lib,
  namespace,
  pkgs,
  ...
}: let
  inherit (lib) mkForce;
  inherit (lib.${namespace}) enabled;
in {
  imports = [./stylix.nix];

  ${namespace} = {
    bundles = {
      common = enabled;

      desktop = {
        enable = true;
        applications = enabled;
      };

      development = enabled;
      shell = enabled;
    };

    cli = {
      access = {
        bitwarden = enabled;
      };

      dev = {
        leetcode = enabled;
      };

      metrics = {
        hyperfine = enabled;
      };

      tools = {
        asciinema = enabled;
        presenterm = enabled;
        rustypaste = enabled;
      };
    };

    desktop.env.tools.brightnessctl = enabled;

    cli.dev.neovim.variant = "full";
  };

  programs = {
    kitty.font.size = mkForce 16;

    noctalia.settings.widget.battery.enabled = true;
  };

  sops.secrets = let
    inherit (config.snowfallorg) user;
  in {
    "ssh/deploy-rs/private" = {
      path = "${user.home.directory}/.ssh/id_ed25519-deploy-rs";
      sopsFile = "${config.${namespace}.bundles.common.sopsPath}/${host}.yaml";
    };
    "ssh/deploy-rs/public" = {
      path = "${user.home.directory}/.ssh/id_ed25519-deploy-rs.pub";
      sopsFile = "${config.${namespace}.bundles.common.sopsPath}/${host}.yaml";
    };
  };

  wayland.windowManager.hyprland.settings.monitor = [
    {
      output = "eDP-1";
      mode = "2880x1800@60";
      position = "0x0";
      scale = "1.5";
    }
    {
      output = "";
      mode = "preferred";
      position = "auto-right";
      scale = "1";
    }
  ];

  home.packages = with pkgs; [
    inputs.deploy-rs.packages.${system}.default

    helix-cli
  ];

  home.stateVersion = "26.11";
}
