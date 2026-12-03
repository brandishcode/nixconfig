{
  self,
  withSystem,
  inputs,
  ...
}:

{
  flake.homeModules.user-test = { ... }: {
    home.homeDirectory = "/home/test";
    home.username = "test";
    home.stateVersion = "26.11";
    programs.git.enable = true;
  };

  flake.homeConfigurations.test = withSystem "x86_64-linux" (
    { pkgs, ... }:
    inputs.home-manager.lib.homeManagerConfiguration {
      inherit pkgs;
      modules = [
        self.homeModules.user-test
      ];
    }
  );
}
