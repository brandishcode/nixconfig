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
      options.programs.yubikey.enable = lib.mkOption {
        default = false;
        example = true;
        type = lib.types.bool;
        description = builtins.readFile ./docs/programs.yubikey.enable.md;
      };

      config.home.packages = lib.mkIf config.programs.yubikey.enable (
        with pkgs;
        [
          yubikey-manager
          yubikey-personalization
        ]
      );
    };
}
