{
  self,
  inputs,
  withSystem,
  ...
}:

{
  perSystem = { pkgs, ... }: {
    packages.neovim =
      (inputs.nixvim.lib.evalNixvim {
        system = pkgs.stdenv.hostPlatform.system;
        modules = [
          ({ config, ... }: {
            nixpkgs.pkgs = withSystem config.nixpkgs.hostPlatform.system (
              { pkgs, ... }:
              pkgs
            );
          })

          # defaults
          self.modules.nixvim.base-config
          # plugins
          self.modules.nixvim.plugin-claudecode
          self.modules.nixvim.plugin-cmp
          self.modules.nixvim.plugin-fugitive
          self.modules.nixvim.plugin-undotree
          self.modules.nixvim.plugin-telescope
          self.modules.nixvim.plugin-lsp-ts_ls
        ];
      }).config.build.package;
  };

  flake.homeModules.neovim =
    {
      pkgs,
      lib,
      config,
      ...
    }:
    let
      cfg = config.programs.myneovim;
    in
    {
      options.programs.myneovim = {
        enable = lib.mkEnableOption "myneovim";
        package = lib.mkOption {
          type = lib.types.package;
          default = self.packages.${pkgs.stdenv.hostPlatform.system}.neovim;
          defaultText = lib.literalExpression "self.packages.\${system}.neovim";
          description = "Personal neovim package built with nixvim.";
        };
      };

      # Note: do not pass this package to programs.neovim.package. Home-manager
      # re-wraps that option with wrapNeovimUnstable, which needs an unwrapped
      # neovim (meta.description), and nixvim's build is already wrapped.
      config = lib.mkIf cfg.enable {
        home.packages = [ cfg.package ];
      };
    };

  imports = [
    ./plugins/claudecode.nix
    ./plugins/cmp.nix
    ./plugins/fugitive.nix
    ./plugins/telescope.nix
    ./plugins/undotree.nix

    ./servers/ts_ls.nix

    ./baseConfig.nix
  ];

}
