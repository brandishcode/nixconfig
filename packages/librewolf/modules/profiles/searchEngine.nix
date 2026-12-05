{ ... }:

{
  flake.homeModules.librewolf =
    { lib, config, ... }:
    let
      commonSettings = import ./common/settings.nix;
      searchEngines = (import ./searchEngines/nixDocs.nix) // (import ./searchEngines/linuxDocs.nix);
      bookmarks = lib.lists.flatten (
        lib.map (bookmarkPath: import bookmarkPath) [
          ./bookmarks/nixBookmarks.nix
          ./bookmarks/linuxBookmarks.nix
          ./bookmarks/protonBookmarks.nix
        ]
      );
    in
    {
      config = lib.mkIf config.programs.librewolf.tnv-addons.myDefaults {
        programs.librewolf.profiles.search-engine = {
          id = 0;
          bookmarks = {
            force = true;
            settings = [
              {
                name = "github";
                tags = [ "git" ];
                keyword = "gh";
                url = "https://github.com/brandishcode";
              }
            ]
            ++ bookmarks;
          };
          search = {
            force = true;
            engines = { } // searchEngines;
          };
          settings = {
            "browser.startup.homepage" = "about:blank";
          }
          // commonSettings;
        };
      };
    };
}
