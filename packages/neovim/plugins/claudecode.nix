{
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
  keymaps = [
    {
      mode = "n";
      action = "<Cmd>ClaudeCode<Cr>";
      key = "<Leader>ac";
    }
    {
      mode = "n";
      key = "<leader>af";
      action = "<cmd>ClaudeCodeFocus<cr>";
      options.desc = "Focus Claude";
    }
    {
      mode = "n";
      key = "<leader>ar";
      action = "<cmd>ClaudeCode --resume<cr>";
      options.desc = "Resume Claude";
    }
    {
      mode = "n";
      key = "<leader>aC";
      action = "<cmd>ClaudeCode --continue<cr>";
      options.desc = "Continue Claude";
    }
    {
      mode = "n";
      key = "<leader>am";
      action = "<cmd>ClaudeCodeSelectModel<cr>";
      options.desc = "Select Claude model";
    }
    {
      mode = "n";
      key = "<leader>ab";
      action = "<cmd>ClaudeCodeAdd %<cr>";
      options.desc = "Add current buffer";
    }
    {
      mode = "v";
      key = "<leader>as";
      action = "<cmd>ClaudeCodeSend<cr>";
      options.desc = "Send to Claude";
    }
    {
      mode = "n";
      key = "<leader>as";
      action = "<cmd>ClaudeCodeTreeAdd<cr>";
      options.desc = "Add file to Claude";
    }
    # Diff management
    {
      mode = "n";
      key = "<leader>aa";
      action = "<cmd>ClaudeCodeDiffAccept<cr>";
      options.desc = "Accept diff";
    }
    {
      mode = "n";
      key = "<leader>ad";
      action = "<cmd>ClaudeCodeDiffDeny<cr>";
      options.desc = "Deny diff";
    }
  ];
}
