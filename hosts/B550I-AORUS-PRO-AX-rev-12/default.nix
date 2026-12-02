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
  flake.homeModules.developer = { pkgs, ... }: {
    home.homeDirectory = "/home/developer";
    home.username = "developer";
    home.stateVersion = "26.11";
    programs = {
      home-manager.enable = true;
      myneovim.enable = true;
      myneovim.settings.lsp.ts_ls = true;
      myneovim.settings.ai.claudecode = true;
      direnv = {
        enable = true;
        enableBashIntegration = true;
        nix-direnv.enable = true;
      };
      ncmpcpp.enable = true;
      chromium.enable = true;
    };
    xdg.autostart.enable = true;
    imports = [
      inputs.sops-nix.homeManagerModules.sops
      # gui
      self.homeModules.fonts
      self.homeModules.gtk
      self.homeModules.qt
      self.homeModules.pointerCursor

      # options and configurations
      self.homeModules.theme
      self.homeModules.theme-tokyonight
      # packages
      self.homeModules.bash
      self.homeModules.calibre
      self.homeModules.fastfetch
      self.homeModules.fcitx5
      self.homeModules.foot
      self.homeModules.git
      self.homeModules.gnupg
      self.homeModules.keepassxc
      self.homeModules.librewolf
      self.homeModules.neovim
      self.homeModules.protonmailDesktop
      self.homeModules.ranger
      self.homeModules.rofi
      self.homeModules.rofi-bluetooth
      self.homeModules.ssh
      self.homeModules.swayNixos
      self.homeModules.swayScreenshot
      self.homeModules.tmux
      self.homeModules.trezor
      self.homeModules.waybar
      self.homeModules.yubikey
      {
        config = {
          sops.defaultSopsFile = ../../secrets/homemanager.yaml;
          sops.defaultSopsFormat = "yaml";
          sops.age.keyFile = "/home/developer/.config/sops/age/keys.txt";
          sops.secrets."git/email" = { };
          sops.secrets."git/name" = { };
          sops.secrets."git/signingkey" = { };
          sops.secrets."git/ssh" = { };
        };
      }
      {
        home.packages = with pkgs; [
          qbittorrent
          lutris
          vlc
          dconf
        ];
      }
    ];
  };

  flake.homeConfigurations.developer = withSystem "x86_64-linux" (
    { pkgs, ... }:
    inputs.home-manager.lib.homeManagerConfiguration {
      inherit pkgs;
      modules = [
        commonPkgs
        self.homeModules.developer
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
        ./sops.nix
        ./system
        inputs.sops-nix.nixosModules.sops
        inputs.home-manager.nixosModules.home-manager
        {
          home-manager.useGlobalPkgs = true;
          home-manager.useUserPackages = true;
          home-manager.users.developer = self.homeModules.developer;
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

  imports = [
    ./boot.nix
    ./graphics.nix
    ./fileSystems.nix
    ./audio.nix
    ./vpn.nix
  ];
}
