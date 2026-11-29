{ ... }:

{
  imports = [ ./modules ];

  flake.homeModules.yubikey =
    {
      pkgs,
      lib,
      config,
      ...
    }:
    {

      options = {
        programs.yubikey = lib.mkOption {
          default = {
            enable = true;
          };
          type = lib.types.attrs;
          description = ''
            Enable yubikey login
          '';
        };
      };

      config = {
        home.packages = lib.mkIf config.programs.yubikey.enable (
          with pkgs;
          [
            yubikey-manager
            yubikey-personalization
          ]
        );
      };
    };
}
