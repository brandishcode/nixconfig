Personal add-ons for `wayland.windowManager.sway`. This is `myDefaults`, and the `terminal.foot` and `launchers` enable options.

NixOS setting, applied when `wayland.windowManager.sway.enable` is true, whether or not this option is enabled:

- `security.polkit.enable = true`.

Why it is needed: polkit is off by default. The [NixOS wiki Sway page](https://wiki.nixos.org/wiki/Sway) says `security.polkit.enable = true` is required for the Home Manager Sway setup. The [NixOS wiki Polkit page](https://wiki.nixos.org/wiki/Polkit) says desktop environments usually enable it as a dependency. This package does not start a polkit authentication agent.

The Sway wiki page also documents NixOS options that are not set here: `programs.sway.enable` with `wrapperFeatures.gtk`, `services.pipewire` and `xdg.portal` for screen sharing, and the gnome-keyring PAM setup.
