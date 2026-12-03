{
  plugins.fugitive.enable = true;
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
  ];
  opts = {
    diffopt = [
      "internal"
      "filler"
      "closeoff"
    ];
  };
}
