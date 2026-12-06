{ ... }:

{
  imports = [ ./modules ];

  flake.homeModules.librewolf =
    { config, lib, ... }:
    let
      cfg = config.programs.librewolf;
    in
    {
      options.programs.librewolf.tnv-addons = lib.mkOption {
        default = { };
        description = ''
          Personal add-ons for `programs.librewolf`. Currently this is `myDefaults`.
        '';
        type = lib.types.submodule {
          options.myDefaults = lib.mkOption {
            default = false;
            type = lib.types.bool;
            description = ''
              Applies personal defaults and profiles to `programs.librewolf`. When enabled, it sets:

              - `languagePacks` to `en-US` and `ja-JP`.
              - `policies`: the download directory set to the home directory, the `keepassxc-browser` extension installed in the navbar, and `NewTabPage` set to `false`.
              - The `search-engine` profile (id 0): bookmarks, custom search engines, and homepage `about:blank`.
              - The `youtube` profile (id 1): homepage `https://www.youtube.com`.
            '';
          };
        };
      };

      config = lib.mkIf cfg.tnv-addons.myDefaults {
        programs.librewolf = {
          languagePacks = [
            "en-US"
            "ja-JP"
          ];
          policies = {
            DefaultDownloadDirectory = "${config.home.homeDirectory}";
            ExtensionSettings = {
              "keepassxc-browser@keepassxc.org" = {
                default_area = "navbar";
                installation_mode = "normal_installed";
                install_url = "https://addons.mozilla.org/firefox/downloads/latest/keepassxc-browser@keepassxc.org/latest.xpi";
              };
            };
            NewTabPage = false;
          };
        };
      };
    };
}
