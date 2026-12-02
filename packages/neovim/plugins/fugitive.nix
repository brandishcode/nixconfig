{
  plugins.fugitive.enable = true;
  keymaps = [
    {
      action = "<cmd>G<cr>";
      key = "<leader>gs";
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
