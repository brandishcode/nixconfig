{ ... }:

{
  flake.homeModules.tmux =
    {
      pkgs,
      lib,
      config,
      ...
    }:
    let
      cfg = config.programs.tmux;
    in
    {
      options.programs.tmux.tnv-addons = lib.mkOption {
        default = { };
        description = builtins.readFile ./docs/programs.tmux.tnv-addons.md;
        type = lib.types.submodule {
          options.myDefaults = lib.mkOption {
            default = false;
            type = lib.types.bool;
            description = builtins.readFile ./docs/programs.tmux.tnv-addons.myDefaults.md;
          };
        };
      };

      config = lib.mkIf cfg.tnv-addons.myDefaults {
        programs = {
          tmux = {
            terminal = "tmux-256color";
            keyMode = "vi";
            extraConfig = ''
              set -s copy-command 'wl-copy'
            '';
            plugins = with pkgs; [
              { plugin = tmuxPlugins.resurrect; }
              {
                plugin = tmuxPlugins.continuum;
                extraConfig = ''
                  set -g @continuum-restore 'on'
                '';
              }
            ];
          };
        };
      };
    };
}
