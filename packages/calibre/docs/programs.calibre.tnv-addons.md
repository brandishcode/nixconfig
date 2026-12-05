Personal add-ons for `programs.calibre`. Currently this is `myDefaults`.

NixOS setting, applied by the host whether or not this option is enabled:

- `services.udisks2.enable = true` and `services.udisks2.mountOnMedia = true`.

Why it is needed: calibre sends books to USB e-readers, and udisks2 is the service that mounts removable drives. The [NixOS wiki Calibre page](https://wiki.nixos.org/wiki/Calibre) suggests this configuration for USB devices. The page says you "might have to" set it, so treat it as a recommendation rather than a hard requirement. The [NixOS wiki Sway page](https://wiki.nixos.org/wiki/Sway) also lists `services.udisks2.enable` for USB auto-mounting.
