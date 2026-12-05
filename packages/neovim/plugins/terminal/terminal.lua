-- A single persistent terminal buffer shown in a floating window.
-- Hiding the window keeps the buffer (and its shell) alive; reopening
-- shows the same buffer again.
local validators = require('tnv.validators')
local winmanagement = require('tnv.winmanagement')

local term = { buf = nil, win = nil }

function Term_open()
  winmanagement.show_float(term, function()
    vim.fn.termopen(vim.o.shell)
  end, 0.8)
  vim.cmd('startinsert')
end

function Term_hide()
  if validators.win_valid(term.win) then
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
      if validators.win_valid(term.win) then
        vim.api.nvim_win_close(term.win, true)
      end
      if validators.buf_valid(term.buf) then
        vim.api.nvim_buf_delete(term.buf, { force = true })
      end
      term.buf = nil
      term.win = nil
    end)
  end,
})
