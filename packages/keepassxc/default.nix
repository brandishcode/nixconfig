{ ... }:

{
  flake.homeModules.keepassxc =
    { config, lib, ... }:
    let
      cfg = config.programs.keepassxc;
    in
    {
      options.programs.keepassxc.tnv-addons = lib.mkOption {
        default = { };
        description = builtins.readFile ./docs/programs.keepassxc.tnv-addons.md;
        type = lib.types.submodule {
          options.myDefaults = lib.mkOption {
            default = false;
            type = lib.types.bool;
            description = builtins.readFile ./docs/programs.keepassxc.tnv-addons.myDefaults.md;
          };
        };
      };

      config = lib.mkIf cfg.tnv-addons.myDefaults {
        programs.keepassxc = {
          autostart = true;
          settings = {
            FdoSecrets.Enabled = true;
            Browser.Enabled = true;
            Browser.UseCustomBrowser = true;
            Browser.CustomBrowserType = "Firefox";
            Browser.CustomBrowserLocation = "${config.home.homeDirectory}/.librewolf/native-messaging-hosts";
            Browser.UpdateBinaryPath = false;
            Security.IconDownloadFallback = true;
          };
        };
      };
    };
}
