{ ... }:

{
  flake.homeModules.user-developer =
    { config, ... }:
    {
      programs = {
        home-manager.enable = true;
        bash = {
          enable = true;
          tnv-addons = {
            editor.neovim = config.programs.myneovim.enable || config.programs.neovim.enable;
            gitBranch = true;
            inNixShell = true;
            myDefaults = true;
            terminal.foot = config.programs.foot.enable;
            upDownHistorySearch = true;
            wayland.attachTmux = true;
          };
        };
        calibre = {
          enable = true;
          tnv-addons.myDefaults = true;
        };
        chromium.enable = true;
        direnv = {
          enable = true;
          enableBashIntegration = true;
          nix-direnv.enable = true;
        };
        fastfetch = {
          enable = true;
          tnv-addons.myDefaults = true;
        };
        foot = {
          enable = true;
          tnv-addons.myDefaults = true;
        };
        git = {
          enable = true;
          tnv-addons = {
            gpgSigning = config.programs.gpg.enable;
            myDefaults = true;
          };
        };
        gpg = {
          enable = true;
          tnv-addons.myDefaults = true;
        };
        keepassxc = {
          enable = true;
          tnv-addons.myDefaults = true;
        };
        librewolf = {
          enable = true;
          tnv-addons.myDefaults = true;
        };
        lutris = {
          enable = true;
          tnv-addons.myDefaults = true;
        };
        myneovim = {
          enable = true;
          settings.ai.claudecode = true;
          settings.lsp.ts_ls = true;
        };
        ncmpcpp.enable = true;
        protonmail-desktop.enable = true;
        ranger = {
          enable = true;
          tnv-addons.myDefaults = true;
        };
        rofi = {
          enable = true;
          tnv-addons = {
            terminal.foot = config.programs.foot.enable;
            myDefaults = true;
          };
        };
        rofi-bluetooth.enable = true;
        ssh = {
          enable = true;
          tnv-addons = {
            githubIdentity = config.programs.git.enable;
            myDefaults = true;
          };
        };
        tmux = {
          enable = true;
          tnv-addons.myDefaults = true;
        };
        trezor-suite.enable = true;
        waybar = {
          enable = true;
          tnv-addons.myDefaults = true;
        };
        yubikey.enable = true;
      };

      wayland.windowManager.sway = {
        enable = true;
        tnv-addons = {
          terminal.foot = config.programs.foot.enable;
          launchers.librewolf = config.programs.librewolf.enable;
          launchers.protonmail = config.programs.protonmail-desktop.enable;
          myDefaults = true;
        };
      };
    };
}
