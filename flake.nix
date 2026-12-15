{
  description = "Loc's NixOS and nix-darwin configuration";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixpkgs-unstable";
    nixos-hardware.url = "github:NixOS/nixos-hardware/master";
    darwin = {
      url = "github:LnL7/nix-darwin/nix-darwin-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    sofka = {
      url = "github:nklmilojevic/sofka";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Not in nixpkgs; its go.mod tracks the newest Go, so build against unstable
    skillshare = {
      url = "github:runkids/skillshare";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
  };

  outputs =
    inputs@{
      nixpkgs,
      nixpkgs-unstable,
      darwin,
      nixos-hardware,
      home-manager,
      sofka,
      skillshare,
      ...
    }:
    let
      packageOverlay =
        final: prev:
        let
          system = final.stdenv.hostPlatform.system;
        in
        {
          unstable = import nixpkgs-unstable {
            inherit system;
            config = prev.config;
            overlays = [ skillshare.overlays.default ];
          };

          unofficial = import ./pkgs { pkgs = final; };
        };

      baseModules = [
        ./base
        {
          nixpkgs.overlays = [
            packageOverlay
            sofka.overlays.default
          ];
        }
      ];

      mkHost =
        {
          host,
          system,
          extraModules ? [ ],
        }:
        let
          platform = nixpkgs.lib.systems.elaborate system;
          builder = if platform.isDarwin then darwin.lib.darwinSystem else nixpkgs.lib.nixosSystem;
          systemModules =
            if platform.isDarwin then
              # The hostname on Darwin is managed by MDM, setting
              # networking.hostName here would fight it on every activation
              [ home-manager.darwinModules.home-manager ]
            else
              [
                home-manager.nixosModules.home-manager
                { networking.hostName = host; }
              ];
        in
        builder {
          inherit system;
          specialArgs = {
            inherit inputs platform;
          };
          modules =
            baseModules
            ++ systemModules
            ++ extraModules
            ++ [
              ./hosts/${host}.nix
            ];
        };
    in
    {
      # ThinkPad X1 Carbon Gen 10, personal machine
      nixosConfigurations.nixos = mkHost {
        host = "nixos";
        system = "x86_64-linux";
        extraModules = [
          nixos-hardware.nixosModules.lenovo-thinkpad-x1-10th-gen
        ];
      };

      # MacBook Pro, work machine
      darwinConfigurations."AM-H6MRWRT99L" = mkHost {
        host = "AM-H6MRWRT99L";
        system = "aarch64-darwin";
      };

      formatter = nixpkgs.lib.genAttrs [
        "aarch64-darwin"
        "x86_64-linux"
      ] (system: nixpkgs.legacyPackages.${system}.nixfmt-tree);

      devShells =
        nixpkgs.lib.genAttrs
          [
            "aarch64-darwin"
            "x86_64-linux"
          ]
          (system: {
            default = nixpkgs.legacyPackages.${system}.mkShell {
              packages = with nixpkgs.legacyPackages.${system}; [
                meson
                ninja
                python3
                nixfmt
                nixfmt-tree
              ];
            };
          });
    };
}
