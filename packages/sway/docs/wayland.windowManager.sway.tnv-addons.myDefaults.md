Applies personal defaults to `wayland.windowManager.sway`. When enabled, it sets:

- `home.packages`: `wl-clipboard` and `swaybg`.
- `programs.swaylock.enable` to `true`.
- `wayland.windowManager.sway.config`: the rofi menu, startup apps, bar, gaps, outputs and wallpaper, workspace output assigns, keybindings, and colours from the theme.
- Keybinding modes:
  - `Mod4+a` opens the `$media_launcher` mode. `v` starts vlc. `Escape` and `Return` leave the mode.
  - With `launchers.librewolf`, the mode also has `l`, which starts librewolf with the `youtube` profile. Its label becomes `[l]ibrewolf [v]lc`.
  - With `launchers.protonmail`, `Mod4+p` opens the `$proton_launcher` mode, where `m` starts Proton Mail. `Escape` and `Return` leave the mode.
- Workspace assigns:
  - Workspace 0: app id `foot`, only with `terminal.foot`.
  - Workspace 1: app id `youtube`.
  - Workspace 5: app id `proton-mail`.
