{
  self,
  withSystem,
  inputs,
  ...
}:

let
  commonPkgs = (
    { config, ... }: {
      nixpkgs.pkgs = withSystem config.nixpkgs.hostPlatform.system (
        { pkgs, ... }:
        pkgs
      );
    }
  );
in
{
  flake.nixosConfigurations.test = withSystem "x86_64-linux" (
    { ... }:
    inputs.nixpkgs.lib.nixosSystem {
      modules = [
        ./hosts/test/hardware-configuration.nix
        ./hosts/test/configuration.nix
        ./hosts/test/virtualization-test.nix
        inputs.home-manager.nixosModules.home-manager
        {
          virtualisation.vmVariant = {
            home-manager.useUserPackages = true;
            home-manager.users.test = self.homeModules.user-test;
          };
        }
      ];
    }
  );

  flake.nixosConfigurations.B550I-AORUS-PRO-AX-rev-12 = withSystem "x86_64-linux" (
    { pkgs, ... }:
    inputs.nixpkgs.lib.nixosSystem {
      modules = [
        commonPkgs
        ({ modulesPath, ... }: {
          imports = [
            (modulesPath + "/installer/scan/not-detected.nix")
          ];
          system.stateVersion = "26.11";
          nix.settings.bash-prompt-prefix = "\\[\\033[43m\\]\\[\\033[1;30m\\](nix-develop)";
          nix.settings.experimental-features = [
            "nix-command"
            "flakes"
          ];
          nixpkgs.hostPlatform = "x86_64-linux";
          environment.systemPackages = with pkgs; [ wireguard-tools ];
          networking.firewall.enable = false;
          networking.firewall.checkReversePath = false;
        })
        self.nixosModules.B550I-AORUS-PRO-AX-rev-12
        self.nixosModules.calibre
        self.nixosModules.yubikey
        self.nixosModules.swayNixos
        self.nixosModules.sddm
        ./hosts/B550I-AORUS-PRO-AX-rev-12/sops.nix
        ./hosts/B550I-AORUS-PRO-AX-rev-12/system
        inputs.sops-nix.nixosModules.sops
        inputs.home-manager.nixosModules.home-manager
        {
          home-manager.useGlobalPkgs = true;
          home-manager.useUserPackages = true;
          home-manager.extraSpecialArgs = {
            system = "x86_64-linux";
          };
          home-manager.users.developer = self.homeModules.user-developer;
        }
        {
          security.pam.services.swaylock = {
            text = ''
              auth include login
            '';
          };
          services.pcscd.enable = true;
          programs.dconf.enable = true;
        }
      ];
    }
  );
}
