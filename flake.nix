{
  description = "brandishcode Own Nix config";

  inputs = {
    flake-parts.url = "github:hercules-ci/flake-parts";
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nur = {
      url = "github:nix-community/nur";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    sops-nix.url = "github:Mic92/sops-nix";
    nixvim = {
      url = "github:nix-community/nixvim/nixos-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    treefmt-nix.url = "github:numtide/treefmt-nix";
    git-hooks-nix.url = "github:cachix/git-hooks.nix";
  };

  outputs =
    inputs@{ flake-parts, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      imports = [
        inputs.flake-parts.flakeModules.modules
        inputs.home-manager.flakeModules.home-manager
        inputs.treefmt-nix.flakeModule
        inputs.git-hooks-nix.flakeModule

        # skills
        ./skills

        # pre-commit
        ./preCommit

        # options
        ./options/theme.nix
        ./options/themes/tokyonight.nix

        # nixos configurations
        ./hosts/B550I-AORUS-PRO-AX-rev-12.nix
        ./hosts/test.nix

        # home manager configurations
        ./users/developer/modules.nix
        ./users/developer/programs.nix
        ./users/developer/sops.nix
        ./users/developer.nix
        ./users/developer/fonts.nix
        ./users/developer/gtk.nix
        ./users/developer/pointerCursor.nix
        ./users/developer/qt.nix
        ./users/test/programs.nix
        ./users/test.nix

        # input managers
        ./inputManagers

        # scripts
        ./scripts/nixos-rebuild-test.nix
        ./scripts/nixos-rebuild-build.nix
        ./scripts/nixos-rebuild-build-all.nix
        ./scripts/nixos-rebuild-switch.nix
        ./scripts/build-neovim.nix
        ./scripts/git-repository-name.nix
        ./scripts/screenshot.nix
        ./scripts/clean-system-profiles.nix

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
          self',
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
              self'.packages.nrbt
              self'.packages.nrbb
              self'.packages.nrbba
              self'.packages.nrbsp
              self'.packages.build-neovim
              self'.packages.clean-system-profiles
            ];
            shellHook = config.pre-commit.shellHook;
          };
          treefmt = {
            programs.nixfmt.enable = true;
          };
        };
    };
}
