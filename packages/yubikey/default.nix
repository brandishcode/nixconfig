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
      options.programs.yubikey.enable = lib.mkEnableOption "yubikey login and management tools";

      config.home.packages = lib.mkIf config.programs.yubikey.enable (
        with pkgs;
        [
          yubikey-manager
          yubikey-personalization
        ]
      );
    };
}
