{ config, ... }:

{
  users.mutableUsers = false;
  users.groups.development = { };

  users.users.developer = {
    isNormalUser = true;
    description = "Developer user";
    extraGroups = [
      "development"
      "networkmanager"
      "wheel"
      "dialout"
      "audio"
    ];
    hashedPasswordFile = config.sops.secrets."users/developer".path;
  };

  users.users.root = {
    isSystemUser = true;
    hashedPasswordFile = config.sops.secrets."users/root".path;
  };
}
