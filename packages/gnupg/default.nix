{ ... }:

{
  flake.homeModules.gnupg =
    {
      pkgs,
      lib,
      config,
      ...
    }:
    {
      programs.gpg = {
        enable = true;
      };

      services.gpg-agent = lib.mkIf config.programs.gpg.enable {
        enable = true;
        enableSshSupport = true;
        pinentry.package = pkgs.pinentry-gnome3;
      };
    };
}
