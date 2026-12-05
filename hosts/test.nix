{
  self,
  withSystem,
  inputs,
  ...
}:

{
  flake.nixosConfigurations.test = withSystem "x86_64-linux" (
    { ... }:
    inputs.nixpkgs.lib.nixosSystem {
      specialArgs = { inherit self; };
      modules = [
        ./test/hardware-configuration.nix
        ./test/boot.nix
        ./test/networking.nix
        ./test/system.nix
        ./test/virtualisation.nix
        inputs.home-manager.nixosModules.home-manager
      ];
    }
  );
}
