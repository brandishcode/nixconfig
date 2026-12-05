{ self, ... }:

{
  virtualisation.vmVariant = {
    users.users.test = {
      isNormalUser = true;
      initialPassword = "test";
    };
    home-manager.useUserPackages = true;
    home-manager.users.test = self.homeModules.user-test;
  };
}
