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
        chromium.enable = true;
        foot = {
          enable = true;
          tnv-addons.myDefaults = true;
        };
        direnv = {
          enable = true;
          enableBashIntegration = true;
          nix-direnv.enable = true;
        };
        myneovim = {
          enable = true;
          settings.ai.claudecode = true;
          settings.lsp.ts_ls = true;
        };
        ncmpcpp.enable = true;
      };
    };
}
