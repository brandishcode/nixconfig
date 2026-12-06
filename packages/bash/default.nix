{ ... }:

{
  flake.homeModules.bash =
    {
      pkgs,
      lib,
      config,
      ...
    }:
    let
      waylandWmEnabled = lib.any (wm: wm.enable) (lib.attrValues config.wayland.windowManager);
      cfg = config.programs.bash;
    in
    {
      options.programs.bash.tnv-addons = lib.mkOption {
        default = { };
        description = ''
          Extra behaviours for `programs.bash`. The enable options add individual prompt, history and editor behaviours. `myDefaults` applies personal defaults.
        '';
        type = lib.types.submodule {
          options.myDefaults = lib.mkOption {
            default = false;
            type = lib.types.bool;
            description = ''
              Applies personal defaults to the regular `programs.bash` options. When enabled, it sets `enableCompletion` to `true`.
            '';
          };
          options.gitBranch = lib.mkOption {
            default = false;
            example = true;
            type = lib.types.bool;
            description = ''
              Sources git's `git-prompt.sh` and sets `PS1` to show the current git branch (via `__git_ps1`). Without it, the prompt is the default `[user@host dir]$` prompt.
            '';
          };
          options.inNixShell = lib.mkOption {
            default = false;
            example = true;
            type = lib.types.bool;
            description = ''
              When `IN_NIX_SHELL` is `impure` or `pure`, prefixes the prompt with a red `(nix-shell#...)` label. Set by both `nix-shell` and `nix develop`.
            '';
          };
          options.upDownHistorySearch = lib.mkOption {
            default = false;
            example = true;
            type = lib.types.bool;
            description = ''
              Binds the up and down arrow keys to `history-search-backward` and `history-search-forward`.
            '';
          };
          options.wayland.attachTmux = lib.mkOption {
            default = false;
            example = true;
            type = lib.types.bool;
            description = ''
              In a Wayland session, a new bash login shell attaches to (or creates) a tmux session named after `$USER`.

              Only takes effect when `programs.tmux.enable` is also true and some `wayland.windowManager.<name>.enable` is true.
            '';
          };
          options.editor.neovim = lib.mkOption {
            default = false;
            example = true;
            type = lib.types.bool;
            description = ''
              Sets `EDITOR` to `nvim`. The developer profile turns this on when `programs.neovim.enable` or `programs.myneovim.enable` is set.
            '';
          };
          options.terminal.foot = lib.mkOption {
            default = false;
            example = true;
            type = lib.types.bool;
            description = ''
              Sets `TERM` to `foot`. The developer profile turns this on when `programs.foot.enable` is set.
            '';
          };
        };
      };

      config =
        let
          sessionVariables = {
            EDITOR = lib.mkIf cfg.tnv-addons.editor.neovim "nvim";
            TERM = lib.mkIf cfg.tnv-addons.terminal.foot "foot";
          };
        in
        {
          warnings =
            lib.optional
              (cfg.tnv-addons.wayland.attachTmux && !(config.programs.tmux.enable && waylandWmEnabled))
              ''
                programs.bash.tnv-addons.wayland.attachTmux has no effect unless the following is enabled
                                - programs.tmux.enable
                                - wayland.windowManager.<name>.enable
              ''
            ++
              lib.optional
                (
                  cfg.tnv-addons.editor.neovim && !(config.programs.neovim.enable || config.programs.myneovim.enable)
                )
                "programs.bash.tnv-addons.editor.neovim is true, but neither programs.neovim.enable nor programs.myneovim.enable is true. EDITOR will be set to nvim without neovim installed."
            ++
              lib.optional (cfg.tnv-addons.terminal.foot && !config.programs.foot.enable)
                "prgograms.bash.tnv-addons.terminal.foot is true, but programs.foot.enable is false. TERM will be set to foot without foot installed.";
          # add home.sessionVariables too to fix terminal inside neovim not inheriting it.
          home.sessionVariables = sessionVariables;
          programs = {
            bash = {
              inherit sessionVariables;
              initExtra = lib.mkMerge [
                (lib.mkIf cfg.tnv-addons.myDefaults ''
                  BASE_PROMPT='\[\033[0;32m\][\u@\h \W]\$\[\033[0;00m\] '
                  export PS1=$BASE_PROMPT
                '')
                (lib.mkIf cfg.tnv-addons.gitBranch ''
                  source ${pkgs.git}/share/bash-completion/completions/git-prompt.sh
                  BASE_PROMPT='\[\033[0;32m\][\u@\h \W]\$\[\033[1;36m\]$(__git_ps1 " %s")\[\033[0;00m\] '
                  export PS1=$BASE_PROMPT
                '')
                (lib.mkIf cfg.tnv-addons.inNixShell ''
                  if [[ "$IN_NIX_SHELL" == "impure" || "$IN_NIX_SHELL" == "pure" ]]; then
                    export PS1='\[\033[41m\]\[\033[1;30m\](nix-shell#$IN_NIX_SHELL)'"''${BASE_PROMPT:-$PS1}"
                  fi
                '')
                (lib.mkIf cfg.tnv-addons.upDownHistorySearch ''
                  bind '"\e[A":history-search-backward'
                  bind '"\e[B":history-search-forward'
                '')
              ];
              # automatically attach tmux to bash shell
              bashrcExtra =
                lib.mkIf (config.programs.tmux.enable && cfg.tnv-addons.wayland.attachTmux && waylandWmEnabled)
                  ''
                    if [ -x "$(command -v tmux)" ] && [ -n "$WAYLAND_DISPLAY" ] && [ -z "$TMUX" ]; then
                      exec tmux new-session -A -s $USER >/dev/null 2>&1
                    fi
                  '';
              enableCompletion = lib.mkIf cfg.tnv-addons.myDefaults true;
            };
          };
        };
    };
}
