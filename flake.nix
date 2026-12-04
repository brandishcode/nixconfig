{
  description = "brandishcode Own Nix config";

  inputs = {
    flake-parts.url = "github:hercules-ci/flake-parts";
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nur.url = "github:nix-community/nur";
    sops-nix.url = "github:Mic92/sops-nix";
    nixvim.url = "github:nix-community/nixvim";
    treefmt-nix.url = "github:numtide/treefmt-nix";
    git-hooks-nix.url = "github:cachix/git-hooks.nix";
  };

  outputs =
    inputs@{ self, flake-parts, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      imports = [
        inputs.flake-parts.flakeModules.modules
        inputs.home-manager.flakeModules.home-manager
        inputs.treefmt-nix.flakeModule
        inputs.git-hooks-nix.flakeModule

        # options
        ./options/theme.nix
        ./options/themes/tokyonight.nix

        # nixos configurations
        ./hosts.nix

        # host modules (B550I-AORUS-PRO-AX-rev-12)
        ./hosts/B550I-AORUS-PRO-AX-rev-12/boot.nix
        ./hosts/B550I-AORUS-PRO-AX-rev-12/graphics.nix
        ./hosts/B550I-AORUS-PRO-AX-rev-12/fileSystems.nix
        ./hosts/B550I-AORUS-PRO-AX-rev-12/audio.nix
        ./hosts/B550I-AORUS-PRO-AX-rev-12/vpn.nix

        # home manager configurations
        ./users/developer.nix
        ./users/test.nix

        # input managers
        ./inputManagers

        # scripts
        ./scripts/nixos-rebuild-test.nix
        ./scripts/nixos-rebuild-build.nix
        ./scripts/nixos-rebuild-switch.nix
        ./scripts/neovim-build.nix
        ./scripts/screenshot.nix

        # packages
        ./packages
      ];
      systems = [
        "x86_64-linux"
        "aarch64-darwin"
      ];
      perSystem =
        {
          pkgs,
          config,
          system,
          ...
        }:
        {
          _module.args.pkgs = import inputs.nixpkgs {
            inherit system;
            config.allowUnfree = true;
          };
          devShells.default = pkgs.mkShell {
            packages = [
              pkgs.sops
              self.packages.${pkgs.stdenv.hostPlatform.system}.nrbt
              self.packages.${pkgs.stdenv.hostPlatform.system}.nrbb
              self.packages.${pkgs.stdenv.hostPlatform.system}.nrbsp
              self.packages.${pkgs.stdenv.hostPlatform.system}.neovim-build
            ];
            shellHook = config.pre-commit.shellHook;
          };
          treefmt = {
            programs.nixfmt.enable = true;
          };
          pre-commit.settings.hooks.nixfmt.enable = true;
          pre-commit.settings.hooks.nixos-rebuild = {
            enable = true;
            name = "Create a Nixos configuration";
            stages = [ "post-commit" ];
            always_run = true;
            entry = "${
              self.packages.${pkgs.stdenv.hostPlatform.system}.nrbb
            }/bin/nrbb test B550I-AORUS-PRO-AX-rev-12";
          };
        };
    };
}
