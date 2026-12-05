{
  description = "NixOS configuration";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11";

    nixos-hardware.url = "github:NixOS/nixos-hardware/master";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    catppuccin = {
      url = "github:catppuccin/nix/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nvim-nixos = {
      url = "github:dqkqd/nvim-nixos";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # https://nix-community.github.io/home-manager/faq/unstable.html
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixos-unstable";

    llm-agents.url = "github:numtide/llm-agents.nix";
  };

  nixConfig = {
    extra-substituters = ["https://cache.numtide.com"];
    extra-trusted-public-keys = ["niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="];
  };

  outputs = inputs @ {
    nixpkgs,
    nixos-hardware,
    home-manager,
    catppuccin,
    nixpkgs-unstable,
    ...
  }: let
    system = "x86_64-linux";
    username = "dqk";
  in {
    nixosConfigurations = {
      legend = nixpkgs.lib.nixosSystem {
        inherit system;
        specialArgs = {
          inherit username;
          pkgsUnstable = import nixpkgs-unstable {
            inherit system;
          };
        };
        modules = [
          ./host/configuration.nix
          inputs.sops-nix.nixosModules.sops

          nixos-hardware.nixosModules.lenovo-thinkpad-t14-amd-gen2
          home-manager.nixosModules.home-manager
          ({config, ...}: {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.extraSpecialArgs = {
              inherit username inputs;
              pkgsUnstable = import nixpkgs-unstable {
                inherit system;
                config = config.nixpkgs.config;
                overlays = config.nixpkgs.overlays;
              };
            };
            home-manager.users.${username} = {
              imports = [
                ./user/home.nix
                catppuccin.homeModules.catppuccin
                inputs.sops-nix.homeManagerModules.sops
              ];
            };
          })
        ];
      };
    };
  };
}
