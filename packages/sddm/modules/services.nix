{ ... }:

{
  flake.nixosModules.sddm =
    {
      pkgs,
      ...
    }:
    {
      config = {
        # Why these are needed (NixOS wiki: https://wiki.nixos.org/wiki/SDDM and https://wiki.nixos.org/wiki/Sway):
        # - sddm.enable: turns on SDDM, the login screen that starts the sway session.
        # - defaultSession / sessionPackages: makes the sway session selectable from the login screen.
        # - wayland.enable: runs SDDM on Wayland. The wiki calls this experimental and does not explain more.
        # - theme: selects the sddm-astronaut theme. extraPackages (qtmultimedia): the repo sets it, the wiki does not say why.
        services.displayManager = {
          defaultSession = "sway";
          sessionPackages = [ pkgs.sway ];
          sddm = {
            theme = "sddm-astronaut-theme";
            enable = true;
            wayland.enable = true;
            package = pkgs.kdePackages.sddm;
            extraPackages = [ pkgs.kdePackages.qtmultimedia ];
          };
        };
      };
    };
}
