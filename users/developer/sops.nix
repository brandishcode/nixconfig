{ inputs, ... }:

{
  flake.homeModules.user-developer = {
    imports = [
      inputs.sops-nix.homeManagerModules.sops
    ];
    config = {
      sops.defaultSopsFile = ../../secrets/homemanager.yaml;
      sops.defaultSopsFormat = "yaml";
      sops.age.keyFile = "/home/developer/.config/sops/age/keys.txt";
      sops.secrets."git/email" = { };
      sops.secrets."git/name" = { };
      sops.secrets."git/signingkey" = { };
      sops.secrets."git/ssh" = { };
    };
  };
}
