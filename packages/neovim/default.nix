{
  self,
  inputs,
  withSystem,
  ...
}:

let
  commonPkgs = (
    { config, ... }: {
      nixpkgs.pkgs = withSystem config.nixpkgs.hostPlatform.system (
        { pkgs, ... }:
        pkgs
      );
    }
  );
  createBase =
    pkgs:
    inputs.nixvim.lib.evalNixvim {
      system = pkgs.stdenv.hostPlatform.system;
      modules = [
        # defaults
        self.modules.nixvim.base-config
        # plugins
        self.modules.nixvim.plugin-cmp
        self.modules.nixvim.plugin-fugitive
        self.modules.nixvim.plugin-undotree
        self.modules.nixvim.plugin-telescope
      ];
    };
in
{
  perSystem = { pkgs, ... }: {
    packages.neovim = (createBase pkgs).config.build.package;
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
        enable = lib.mkEnableOption "Personal neovim configuration using nixvim";
        settings = lib.mkOption {
          description = "Additional settings";
          default = { };
          type = lib.types.submodule {
            options.lsp.ts_ls = lib.mkEnableOption "Include ts_ls LSP server";
            options.ai.claudecode = lib.mkEnableOption "Include claudecode plugin";
          };
        };
      };

      # Note: do not pass this package to programs.neovim.package. Home-manager
      # re-wraps that option with wrapNeovimUnstable, which needs an unwrapped
      # neovim (meta.description), and nixvim's build is already wrapped.
      config = lib.mkIf cfg.enable {
        home.packages = [
          ((createBase pkgs).extendModules {
            modules =
              lib.optionals cfg.settings.lsp.ts_ls [ self.modules.nixvim.plugin-lsp-ts_ls ]
              ++ lib.optionals cfg.settings.ai.claudecode [
                commonPkgs
                self.modules.nixvim.plugin-claudecode
              ];
          }).config.build.package
        ];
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
