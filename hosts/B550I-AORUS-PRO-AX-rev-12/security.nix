{ ... }:

{
  security.rtkit.enable = true;
  security.pam.services.swaylock.text = ''
    auth include login
  '';
}
