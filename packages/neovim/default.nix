{
  self,
  inputs,
  ...
}:

let
  createBase =
    {
      lib,
      pkgs,
      stdenv,
      evalNixvim,
      nixvim,
      withLspTs_ls ? false,
      withAiClaude ? false,
    }:
    evalNixvim {
      system = stdenv.hostPlatform.system;
      modules = [
        { nixpkgs.pkgs = pkgs; }

        # defaults
        nixvim.base-config
        # plugins
        nixvim.plugin-cmp
        nixvim.plugin-fugitive
        nixvim.plugin-undotree
        nixvim.plugin-telescope
      ]
      ++ lib.optional withLspTs_ls nixvim.plugin-lsp-ts_ls
      ++ lib.optional withAiClaude nixvim.plugin-claudecode;
    };

  # Overridable: `neovim.override { withLspTs_ls = true; }` rebuilds with the flags.
  mkNeovim =
    pkgs:
    pkgs.lib.makeOverridable (
      {
        withLspTs_ls ? false,
        withAiClaude ? false,
      }:
      (pkgs.callPackage createBase {
        evalNixvim = inputs.nixvim.lib.evalNixvim;
        nixvim = self.modules.nixvim;
        inherit withLspTs_ls withAiClaude;
      }).config.build.package
    ) { };

  buildNeovim = pkgs: args: (mkNeovim pkgs).override args;
in
{
  perSystem = { pkgs, ... }: {
    packages.neovim = mkNeovim pkgs;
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
          (buildNeovim pkgs {
            withLspTs_ls = cfg.settings.lsp.ts_ls;
            withAiClaude = cfg.settings.ai.claudecode;
          })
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
