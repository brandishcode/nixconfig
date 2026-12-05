{ ... }:

{
  flake.nixosModules.sddm =
    {
      pkgs,
      config,
      ...
    }:
    {
      config = {
        # Why these are needed: the NixOS wiki SDDM page does not cover these variables.
        # - WLR_NO_HARDWARE_CURSORS: a wlroots setting for Wayland compositors such as sway.
        # - NIXOS_OZONE_WL: runs Chromium and Electron apps on Wayland.
        environment.sessionVariables = {
          WLR_NO_HARDWARE_CURSORS = "1";
          NIXOS_OZONE_WL = "1";
        };

        environment.systemPackages = [
          (pkgs.sddm-astronaut.override {
            themeConfig = {
              Background = "${config.home-manager.users.developer.theme.backgrounds.tokyonight}";
              FormPosition = "left";
            };
          })
        ];
      };
    };
}
