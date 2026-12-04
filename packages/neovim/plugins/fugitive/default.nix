{
  plugins.fugitive.enable = true;
  extraConfigLua = builtins.readFile ./gpedit.lua;
  keymaps = [
    {
      mode = "n";
      action = "<cmd>tab G<cr>";
      key = "<leader>G";
    }
    {
      mode = "n";
      action = "<cmd>tab Gdiffsplit<cr>";
      key = "<leader>Gd";
    }
    {
      mode = "n";
      action = {
        __raw = ''
          function()
            vim.cmd('Gpedit ' .. vim.fn.input({ prompt = 'Gpedit > ', completion = 'customlist,fugitive#EditComplete' }))
          end
        '';
      };
      key = "<leader>Gpv";
      options.desc = "Gpedit with arguments";
    }
    {
      mode = "n";
      action = "<cmd>pclose<cr>";
      key = "<leader>Gpc";
      options.desc = "Close Gpedit preview";
    }
    {
      mode = "n";
      action = "<cmd>lua if Gpedit_active() then vim.notify('Close the Gpedit preview first', vim.log.levels.WARN) else vim.cmd('tabclose') end<cr>";
      key = "<leader>tc";
      options.desc = "Close tab (blocked while Gpedit preview is open)";
    }
  ];
  opts = {
    diffopt = [
      "internal"
      "filler"
      "closeoff"
    ];
  };
}
