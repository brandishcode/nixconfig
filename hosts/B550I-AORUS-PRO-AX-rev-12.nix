{
  self,
  withSystem,
  inputs,
  ...
}:

let
  commonPkgs =
    { config, ... }:
    {
      nixpkgs.pkgs = withSystem config.nixpkgs.hostPlatform.system (
        { pkgs, ... }:
        pkgs
      );
    };
in
{
  flake.nixosConfigurations.B550I-AORUS-PRO-AX-rev-12 = withSystem "x86_64-linux" (
    { ... }:
    inputs.nixpkgs.lib.nixosSystem {
      specialArgs = {
        inherit self;
        nixosConfigurationName = "B550I-AORUS-PRO-AX-rev-12";
      };
      modules = [
        commonPkgs

        ./B550I-AORUS-PRO-AX-rev-12/boot.nix
        ./B550I-AORUS-PRO-AX-rev-12/fileSystems.nix
        ./B550I-AORUS-PRO-AX-rev-12/hardware.nix
        ./B550I-AORUS-PRO-AX-rev-12/environment.nix
        ./B550I-AORUS-PRO-AX-rev-12/networking.nix
        ./B550I-AORUS-PRO-AX-rev-12/services.nix
        ./B550I-AORUS-PRO-AX-rev-12/systemd.nix
        ./B550I-AORUS-PRO-AX-rev-12/security.nix
        ./B550I-AORUS-PRO-AX-rev-12/programs.nix
        ./B550I-AORUS-PRO-AX-rev-12/users.nix
        ./B550I-AORUS-PRO-AX-rev-12/time.nix
        ./B550I-AORUS-PRO-AX-rev-12/i18n.nix
        ./B550I-AORUS-PRO-AX-rev-12/nix.nix
        ./B550I-AORUS-PRO-AX-rev-12/nixpkgs.nix
        ./B550I-AORUS-PRO-AX-rev-12/system.nix

        self.nixosModules.calibre
        self.nixosModules.lutris
        self.nixosModules.sddm
        self.nixosModules.swayNixos
        self.nixosModules.yubikey

        inputs.sops-nix.nixosModules.sops
        ./B550I-AORUS-PRO-AX-rev-12/sops.nix

        inputs.home-manager.nixosModules.home-manager
        ./B550I-AORUS-PRO-AX-rev-12/home-manager.nix
      ];
    }
  );
}
