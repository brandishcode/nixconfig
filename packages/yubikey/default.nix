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
        description = ''
          Installs `yubikey-manager` and `yubikey-personalization` for the user.

          Setting this option also turns on the NixOS settings below. They only apply when this option is enabled, and Home Manager cannot set them.

          - `services.udev.packages = [ pkgs.yubikey-personalization ]`: installs the udev rules that let user sessions access the key. Why: without them the key is not usable from user space. See the [NixOS wiki Yubikey page](https://wiki.nixos.org/wiki/Yubikey).
          - `security.pam.services.login.u2f.enable` and `security.pam.services.sudo.u2f.enable`: use the key (pam_u2f) as a factor for login and sudo. Why: this is the PAM hook that accepts the key. See the [NixOS wiki Yubikey page](https://wiki.nixos.org/wiki/Yubikey).
          - `security.pam.services.login.unixAuth = false` and `security.pam.services.sudo.unixAuth = false`: the key becomes the only factor, with no password fallback. Why: this is the setup the wiki describes. A lost or broken key then blocks login and sudo, so enroll a backup key.
          - `security.pam.yubico` with `mode = "challenge-response"` and `debug = true`: the OTP-based alternative that the wiki describes, set alongside U2F.

          Not set here: `services.pcscd` (smart-card mode, which the wiki says can conflict with gpg-agent) and `programs.gnupg.agent`.
        '';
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
