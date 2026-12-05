# bash

Home Manager module for bash, defined in `default.nix` as `flake.homeModules.bash`.

## programs.bash.tnv-addons

`programs.bash.tnv-addons` extends the Home Manager `programs.bash` option set with a
submodule of additional behaviors.

| Option | Effect |
| --- | --- |
| programs.bash.tnv-addons.gitBranch | Sources git's `git-prompt.sh` and sets `PS1` to show the current git branch (via `__git_ps1`). Without it, the prompt is the default `[user@host dir]$` prompt. |
| programs.bash.tnv-addons.inNixShell | When `IN_NIX_SHELL` is `impure` or `pure`, prefixes the prompt with a red `(nix-shell#...)` label. |
| programs.bash.tnv-addons.upDownHistorySearch | Binds the up and down arrow keys to `history-search-backward` and `history-search-forward`. |
| programs.bash.tnv-addons.editor.neovim | Sets `EDITOR = "nvim"`. Defaults to `true` when `programs.neovim.enable` or `programs.myneovim.enable` is set. |
| programs.bash.tnv-addons.wayland.attachTmux | In a Wayland session, a new bash login shell attaches to (or creates) a tmux session named after `$USER`. |
| programs.bash.tnv-addons.myDefaults | Applies personal defaults to regular `programs.bash` options. See [myDefaults](#mydefaults). |
| programs.bash.tnv-addons.terminal.foot | Sets `EDITOR = "foot"`. Defaults to `true` when `programs.foot.enable` is set. |

### myDefaults

`programs.bash.tnv-addons.myDefaults` (default `false`) applies personal defaults to the regular
`programs.bash` options. It is a single switch: when `true`, it sets:

- enableCompletion = true

### Notes

- `programs.bash.sessionVariables` are also appiled to `home.sessionVariables`.
- `programs.bash.tnv-addons.inNixShell` is set by both `nix-shell` and `nix develop`.
- `programs.bash.tnv-addons.wayland.attachTmux` only takes effect when `programs.tmux.enable` is also true and some `wayland.windowManager.<name>.enable` is true. 
