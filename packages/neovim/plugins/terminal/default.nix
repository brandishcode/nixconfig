{
  # A single persistent terminal buffer shown in a floating window.
  # Hiding the window keeps the buffer (and its shell) alive; reopening
  # shows the same buffer again.
  extraConfigLua = builtins.readFile ./terminal.lua;

  keymaps = [
    {
      mode = "n";
      key = "<leader>to";
      action = "<cmd>lua Term_open()<cr>";
      options.desc = "Open floating terminal";
    }
    {
      mode = "n";
      key = "<leader>th";
      action = "<cmd>lua Term_hide()<cr>";
      options.desc = "Hide floating terminal";
    }
    {
      mode = "n";
      key = "<leader>ts";
      action = "<cmd>lua Term_open()<cr>";
      options.desc = "Show floating terminal again";
    }
    {
      mode = "t";
      key = "<C-q>";
      action = ''<C-\><C-n><cmd>lua Term_hide()<cr>'';
      options.desc = "Hide floating terminal from terminal mode";
    }
  ];
}
