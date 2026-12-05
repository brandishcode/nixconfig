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
        description = "tnv keepassxc addons";
        type = lib.types.submodule {
          options.myDefaults = lib.mkOption {
            default = false;
            type = lib.types.bool;
            description = ''
              Personal defaults for `programs.keepassxc`.
            '';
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
