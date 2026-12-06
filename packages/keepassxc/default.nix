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
        description = ''
          Personal add-ons for `programs.keepassxc`. Currently this is `myDefaults`.
        '';
        type = lib.types.submodule {
          options.myDefaults = lib.mkOption {
            default = false;
            type = lib.types.bool;
            description = ''
              Applies personal defaults to `programs.keepassxc`. When enabled, it sets:

              - `autostart` to `true`.
              - `settings`: the Secret Service API (`FdoSecrets`), browser integration with a custom Firefox-type browser using the native messaging hosts in `~/.librewolf/native-messaging-hosts`, and `Security.IconDownloadFallback`.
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
