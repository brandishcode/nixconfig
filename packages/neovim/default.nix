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
    {
      options = {
        programs.myneovim = lib.mkOption {
          default = {
            enable = true;
            package = self.packages.${pkgs.stdenv.hostPlatform.system}.neovim;

          };
          type = lib.types.attrs;
          description = ''
            Personal neovim package using nixvim
          '';
        };
      };
      config = {
        home.packages = lib.mkIf config.programs.myneovim.enable [ config.programs.myneovim.package ];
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
