{ ... }:

{
  flake.nixosModules.yubikey =
    {
      pkgs,
      lib,
      config,
      ...
    }:
    {
      services.udev.packages = lib.mkIf config.home-manager.users.developer.programs.yubikey.enable [
        pkgs.yubikey-personalization
      ];
    };
}
