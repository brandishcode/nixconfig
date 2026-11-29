{ ... }:

{
  flake.nixosModules.yubikey = { lib, config, ... }: {
    security.pam = lib.mkIf config.home-manager.users.developer.programs.yubikey.enable {
      services = {
        login.u2f.enable = true;
        sudo.u2f.enable = true;
      };
      yubico = {
        enable = true;
        debug = true;
        mode = "challenge-response";
      };
    };
  };
}
