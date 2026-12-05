In a Wayland session, a new bash login shell attaches to (or creates) a tmux session named after `$USER`.

Only takes effect when `programs.tmux.enable` is also true and some `wayland.windowManager.<name>.enable` is true.
