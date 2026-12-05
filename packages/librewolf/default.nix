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
        description = builtins.readFile ./docs/programs.librewolf.tnv-addons.md;
        type = lib.types.submodule {
          options.myDefaults = lib.mkOption {
            default = false;
            type = lib.types.bool;
            description = builtins.readFile ./docs/programs.librewolf.tnv-addons.myDefaults.md;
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
