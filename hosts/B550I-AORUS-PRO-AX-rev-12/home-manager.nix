{
  self,
  nixosConfigurationName ? "none",
  ...
}:

{
  home-manager.useGlobalPkgs = true;
  home-manager.useUserPackages = true;
  home-manager.extraSpecialArgs = {
    system = "x86_64-linux";
    inherit nixosConfigurationName;
  };
  home-manager.users.developer = self.homeModules.user-developer;
}
