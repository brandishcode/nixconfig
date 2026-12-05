{ ... }:

{
  flake.homeModules.librewolf =
    { config, lib, ... }:
    let
      commonSettings = import ./common/settings.nix;
    in
    {
      config = lib.mkIf config.programs.librewolf.tnv-addons.myDefaults {
        programs.librewolf.profiles.youtube = {
          id = 1;
          settings = {
            "browser.startup.homepage" = "https://www.youtube.com";
          }
          // commonSettings;
        };
      };
    };
}
