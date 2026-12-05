{
  self,
  withSystem,
  inputs,
  ...
}:

{
  flake.homeModules.user-developer =
    {
      system,
      pkgs,
      lib,
      config,
      nixosConfigurationName,
      ...
    }:
    {
      home.homeDirectory = "/home/developer";
      home.username = "developer";
      home.stateVersion = "26.11";
      xdg.autostart.enable = true;
      imports = [
        inputs.sops-nix.homeManagerModules.sops
        # skills
        self.homeModules.agentSkills

        self.homeModules.bash
        # gui
        self.homeModules.fonts
        self.homeModules.gtk
        self.homeModules.qt
        self.homeModules.pointerCursor

        # options and configurations
        self.homeModules.theme
        self.homeModules.theme-tokyonight
        # packages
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
          home.file.".claude/skills/post-commit-option-nixos-rebuild/SILL.md".source =
            ../skills/post-commit-option-nixos-rebuild.md;
          home.file.".claude/skills/post-commit-option-nixos-rebuild/scripts/git-repository-name".source =
            withSystem system
              ({ self', ... }: "${self'.packages.git-repository-name}/bin/git-repository-name");
        }
        {
          config = {
            warnings =
              lib.optional (nixosConfigurationName == "none")
                "nixosConfigurationName is set to none, ignore if running as standalone Home Manager configurations";
            # home.sessionVariables lands in hm-session-vars.sh, which .bashrc sources,
            # so non-login shells (e.g. the neovim terminal) get it too.
            home.sessionVariables.NIXCONFIGURATION = lib.mkIf (
              nixosConfigurationName != "none"
            ) nixosConfigurationName;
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
              bash = {
                enable = true;
                tnv-addons = {
                  myDefaults = true;
                  gitBranch = true;
                  inNixShell = true;
                  upDownHistorySearch = true;
                  wayland.attachTmux = true;
                  editor.neovim = config.programs.myneovim.enable || config.programs.neovim.enable;
                  terminal.foot = config.programs.foot.enable;
                };
              };
            };
          };
        }
        {
          config = {
            sops.defaultSopsFile = ../secrets/homemanager.yaml;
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
      extraSpecialArgs = {
        system = "x86_64-linux";
      };
      modules = [
        ({ config, ... }: {
          nixpkgs.pkgs = withSystem config.nixpkgs.hostPlatform.system (
            { pkgs, ... }:
            pkgs
          );
        })
        self.homeModules.user-developer
      ];
    }
  );
}
