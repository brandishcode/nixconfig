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
        description = "tnv bash addons";
        type = lib.types.submodule {
          options.myDefaults = lib.mkOption {
            default = false;
            type = lib.types.bool;
            description = ''
              Personal defaults for `programs.bash`.
            '';
          };
          options.gitBranch = lib.mkEnableOption "the git branch in the bash prompt";
          options.inNixShell = lib.mkEnableOption "the nix-shell label in the bash prompt";
          options.upDownHistorySearch = lib.mkEnableOption "up/down arrow prefix history search";
          options.wayland.attachTmux = lib.mkEnableOption "attaching to a tmux session when opening a bash shell in Wayland (requires programs.tmux.enable)";
          options.editor.neovim = lib.mkEnableOption "setting EDITOR to nvim";
          options.terminal.foot = lib.mkEnableOption "setting TERM to foot";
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
              "programs.bash.tnv-addons.wayland.attachTmux has no effect unless programs.tmux.enable is true and a wayland.windowManager.<name>.enable is true. Check either."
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
