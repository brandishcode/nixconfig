{ ... }:

{
  flake.homeModules.protonmailDesktop =
    {
      pkgs,
      lib,
      config,
      ...
    }:
    {
      options = {
        programs.protonmail-desktop = lib.mkOption {
          default = {
            enable = true;
            package = pkgs.protonmail-desktop;
          };
          type = lib.types.attrs;
          description = ''
            ProtonMail Desktop Application
          '';
        };
      };

      config = {
        home.packages = lib.mkIf config.programs.protonmail-desktop.enable [
          config.programs.protonmail-desktop.package
        ];
      };
    };
}
