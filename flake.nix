{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    stylix = {
      url = "github:nix-community/stylix/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    devshell.url = "github:numtide/devshell";
    treefmt-nix.url = "github:numtide/treefmt-nix";
    deploy-rs = {
      url = "github:serokell/deploy-rs";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    devenv = {
      url = "github:cachix/devenv";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    asciinema.url = "github:asciinema/asciinema-server";
    impermanence.url = "github:nix-community/impermanence";
    jiratui.url = "github:whyisdifficult/jiratui";
    nix-minecraft.url = "github:infinidoge/nix-minecraft";
    noctalia.url = "github:noctalia-dev/noctalia/cachix";
    openspec.url = "github:fission-ai/openspec";
    walker.url = "github:abenz1267/walker";
    xremap.url = "github:xremap/nix-flake";

    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixos-wsl = {
      url = "github:nix-community/nixos-wsl";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    snowfall-lib = {
      url = "git+https://git.cpatino.com/c4patino/snowfallorg-lib?ref=main";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    yumevim-nix.url = "git+https://git.cpatino.com/c4patino/yumevim-nix?ref=main";
    dotfiles = {
      url = "git+https://git.cpatino.com/c4patino/dotfiles?ref=main";
      flake = false;
    };
  };

  outputs = {
    snowfall-lib,
    treefmt-nix,
    ...
  } @ inputs:
    snowfall-lib.mkFlake {
      inherit inputs;
      src = ./.;

      deploy =
        (import ./deploy.nix {
          inherit inputs;
          inherit (inputs) self;
        }).deploy;

      channels-config = {
        allowUnfree = true;
        permittedInsecurePackages = [
          "firefox-esr-140-bin-unwrapped-140.17.0esr"
          "mono-5.20.1.34"
        ];
      };

      snowfall = {
        namespace = "yumeami";
        meta = {
          name = "yumeami";
          title = "yumeami";
        };
      };

      alias = {
        shells.default = "yumeami";
        templates.default = "devshell";
      };

      templates = {
        devenv.description = "devenv development environment";
        devenv-flake.description = "devenv flake-based development environment";
        devshell.description = "nixpkgs mkshell development environment";

        latex-aaai.description = "latex aaai paper template";
        latex-aamas.description = "latex aamas paper template";
        latex-chicago.description = "latex chicago paper template";
        latex-ieee.description = "latex ieee paper template";
      };

      outputs-builder = channels: let
        treefmtConfig = {...}: {
          projectRootFile = "flake.nix";
          programs = {
            alejandra.enable = true;
            keep-sorted.enable = true;
            prettier.enable = true;
            stylua.enable = true;
            taplo.enable = true;
            terraform.enable = true;
            yamlfmt.enable = true;
          };
          settings = {
            global.excludes = [
              ".forgejo/**"
              "inputs/**"
              "secrets/**"
            ];
          };
        };
        treefmtEval = treefmt-nix.lib.evalModule (channels.nixpkgs) (treefmtConfig {pkgs = channels.nixpkgs;});

        system = channels.nixpkgs.stdenv.hostPlatform.system;
      in {
        formatter = treefmtEval.config.build.wrapper;

        checks =
          (inputs.deploy-rs.lib.${system}.deployChecks inputs.self.deploy)
          // {
            format = treefmtEval.config.build.check inputs.self;
          };
      };
    };
}
