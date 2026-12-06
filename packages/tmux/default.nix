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
        description = ''
          Personal add-ons for `programs.tmux`. Currently this is `myDefaults`.
        '';
        type = lib.types.submodule {
          options.myDefaults = lib.mkOption {
            default = false;
            type = lib.types.bool;
            description = ''
              Applies personal defaults to `programs.tmux`. When enabled, it sets:

              - `terminal` to `tmux-256color`.
              - `keyMode` to `vi`.
              - `extraConfig` to copy to the clipboard with `wl-copy`.
              - `plugins`: `tmuxPlugins.resurrect` and `tmuxPlugins.continuum`, with continuum restore turned on.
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
