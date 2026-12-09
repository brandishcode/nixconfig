{ inputs, ... }:

let
  # Evaluates the base nixvim configuration and returns the evaluated module
  # (not the package itself; callers read `.config.build.package`).
  #
  # Arguments (supplied by `pkgs.callPackage`, so most are taken from the package set):
  #   lib, pkgs, stdenv - standard nixpkgs inputs; `pkgs` is also forced into
  #                       nixvim via `nixpkgs.pkgs` so plugins use the same set.
  #   evalNixvim        - nixvim's `evalNixvim` function, passed in by `mkNeovim`.
  #   lsp.ts_ls         - when true, adds the ts_ls language server config.
  #   lsp.jdk8          - when true, adds jdtls with a JavaSE-1.8 runtime.
  #   lsp.jdk17         - when true, adds jdtls with a JavaSE-17 runtime.
  #   ai.claude         - when true, adds the claudecode plugin config.
  #   ai.copilot        - when true, adds the agentic.nvim plugin (Copilot provider).
  #
  # Always-on modules: baseConfig.nix, cmp, fugitive, undotree, telescope, terminal.
  createBase =
    {
      lib,
      pkgs,
      stdenv,
      evalNixvim,
      lsp ? { },
      ai ? { },
      additionalNixvimModules ? { },
    }:
    evalNixvim {
      system = stdenv.hostPlatform.system;
      modules = [
        { nixpkgs.pkgs = pkgs; }

        # defaults
        ./baseConfig.nix
        ./lua
        # plugins
        ./plugins/cmp.nix
        ./plugins/fugitive
        ./plugins/undotree.nix
        ./plugins/telescope.nix
        ./plugins/terminal
      ]
      ++ lib.optional (lsp.ts_ls or false) ./servers/ts_ls.nix
      ++ lib.optional ((lsp.jdk8 or false) || (lsp.jdk17 or false)) (
        import ./servers/jdtls.nix {
          jdk8 = lsp.jdk8 or false;
          jdk17 = lsp.jdk17 or false;
        }
      )
      ++ lib.optional (ai.claude or false) ./plugins/claudecode.nix
      ++ lib.optional (ai.copilot or false) ./plugins/agentic.nix
      ++ [ additionalNixvimModules ];
    };

  # Overridable: `neovim.override { lsp = { ts_ls = true; }; ai = { claude = true; }; }`
  # rebuilds with the flags.
  mkNeovim =
    pkgs:
    pkgs.lib.makeOverridable (
      {
        lsp ? { },
        ai ? { },
        additionalNixvimModules ? { },
      }:
      (pkgs.callPackage createBase {
        evalNixvim = inputs.nixvim.lib.evalNixvim;
        inherit lsp ai additionalNixvimModules;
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
            options.lsp.jdk8 = lib.mkEnableOption "Include jdtls with a JavaSE-1.8 runtime";
            options.lsp.jdk17 = lib.mkEnableOption "Include jdtls with a JavaSE-17 runtime";
            options.ai.claudecode = lib.mkEnableOption "Include claudecode plugin";
            options.ai.copilot = lib.mkEnableOption "Include agentic.nvim plugin (Copilot provider)";
            options.additionalNixvimModules = lib.mkOption {
              description = "Additional nixvim module (attrset, function or path) merged into the neovim config";
              default = { };
              type = lib.types.deferredModule;
            };
          };
        };
      };

      # Note: do not pass this package to programs.neovim.package. Home-manager
      # re-wraps that option with wrapNeovimUnstable, which needs an unwrapped
      # neovim (meta.description), and nixvim's build is already wrapped.
      config = lib.mkIf cfg.enable {
        home.packages = [
          (buildNeovim pkgs {
            lsp.ts_ls = cfg.settings.lsp.ts_ls;
            lsp.jdk8 = cfg.settings.lsp.jdk8;
            lsp.jdk17 = cfg.settings.lsp.jdk17;
            ai.claude = cfg.settings.ai.claudecode;
            ai.copilot = cfg.settings.ai.copilot;
            additionalNixvimModules = cfg.settings.additionalNixvimModules;
          })
        ];
      };
    };
}
