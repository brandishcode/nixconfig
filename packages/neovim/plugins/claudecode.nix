{ ... }:

{
  flake.modules.nixvim.plugin-claudecode = {
    plugins.claudecode = {
      enable = true;
      settings = {
        diff_opts = {
          layout = "horizontal";
          open_in_new_tab = true;
        };
        log_level = "debug";
        terminal = {
          split_side = "right";
        };
      };
    };
  };
}
