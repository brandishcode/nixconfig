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
        description = "tnv tmux addons";
        type = lib.types.submodule {
          options.myDefaults = lib.mkOption {
            default = false;
            type = lib.types.bool;
            description = ''
              Personal defaults for `programs.tmux`.
            '';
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
