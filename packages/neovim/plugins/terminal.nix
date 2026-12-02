{
  # A single persistent terminal buffer shown in a floating window.
  # Hiding the window keeps the buffer (and its shell) alive; reopening
  # shows the same buffer again.
  extraConfigLua = ''
    local term = { buf = nil, win = nil }

    local function valid_win()
      return term.win and vim.api.nvim_win_is_valid(term.win)
    end

    function Term_open()
      if valid_win() then
        vim.api.nvim_set_current_win(term.win)
      else
        if not (term.buf and vim.api.nvim_buf_is_valid(term.buf)) then
          term.buf = vim.api.nvim_create_buf(false, true)
          vim.bo[term.buf].bufhidden = 'hide'
        end
        term.win = vim.api.nvim_open_win(term.buf, true, {
          relative = 'editor',
          width = math.floor(vim.o.columns * 0.8),
          height = math.floor(vim.o.lines * 0.8),
          row = math.floor(vim.o.lines * 0.1),
          col = math.floor(vim.o.columns * 0.1),
          style = 'minimal',
          border = 'rounded',
        })
        if vim.bo[term.buf].buftype ~= 'terminal' then
          vim.fn.termopen(vim.o.shell)
        end
      end
      vim.cmd('startinsert')
    end

    function Term_hide()
      if valid_win() then
        vim.api.nvim_win_close(term.win, false)
      end
      term.win = nil
    end

    -- When the shell exits, drop the buffer so the next open starts a fresh shell.
    vim.api.nvim_create_autocmd('TermClose', {
      callback = function(ev)
        if ev.buf ~= term.buf then
          return
        end
        vim.schedule(function()
          if valid_win() then
            vim.api.nvim_win_close(term.win, true)
          end
          if term.buf and vim.api.nvim_buf_is_valid(term.buf) then
            vim.api.nvim_buf_delete(term.buf, { force = true })
          end
          term.buf = nil
          term.win = nil
        end)
      end,
    })
  '';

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
    {
      mode = "t";
      key = "<Esc><Esc>";
      action = ''<C-\><C-n>'';
      options.desc = "Leave terminal mode";
    }
  ];
}
