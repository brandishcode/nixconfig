-- :Gpedit always opens the preview in a vertical split.
-- Other windows in the tab are closed (their buffers stay loaded/hidden) and
-- the previous layout is restored when the preview closes. The window that ran
-- :Gpedit is protected while the preview is open.

local winmanagement = require('tnv.winmanagement')
local validators = require('tnv.validators')

-- state = { src_win, src_leaf, preview_win, tree, leaves, resize_cmd } | nil
local state = nil

local function restore()
  local s = state
  state = nil
  if s then
    winmanagement.restore_layout(s)
  end
end

local function gpedit(opts)
  if opts.bang then
    vim.api.nvim_err_writeln('Gpedit: ! is not supported')
    return
  end

  -- Re-running while a preview is open: close it and restore the layout first.
  if state then
    pcall(vim.api.nvim_win_close, state.preview_win, true)
    restore()
  end

  state = winmanagement.capture()

  -- Hide other windows; nvim's default 'hidden' keeps their buffers loaded.
  pcall(vim.cmd, 'silent only')

  local ok, err = pcall(vim.cmd, vim.fn['fugitive#Open']('pedit', 0, 'vertical', opts.args))
  if not ok then
    vim.api.nvim_err_writeln(tostring(err))
  end

  state.preview_win = winmanagement.find_preview_win()

  if not state.preview_win then
    restore()
    return
  end

  -- Only the source and preview windows remain, so equalizing gives a 50:50 split.
  vim.cmd('wincmd =')
  vim.api.nvim_set_current_win(state.src_win)
  vim.wo[state.src_win].winfixbuf = true
end

local function setup()
  local group = vim.api.nvim_create_augroup('GpeditPreview', { clear = true })

  vim.api.nvim_create_autocmd('WinClosed', {
    group = group,
    callback = function(ev)
      local id = tonumber(ev.match)
      if state and state.preview_win == id then
        vim.schedule(function()
          if state and state.preview_win == id then
            restore()
          end
        end)
      end
    end,
  })

  -- The window that ran :Gpedit must not be closed while the preview is open.
  vim.api.nvim_create_autocmd('QuitPre', {
    group = group,
    callback = function()
      if state and vim.api.nvim_get_current_win() == state.src_win then
        error('Gpedit: close the preview first (:pclose)')
      end
    end,
  })

  -- Typed :close / :quit / :bdelete on the source window are refused while the
  -- preview is open. An abbreviation only changes the command line when it is
  -- exactly that word; anything else is typed as-is.
  local guarded = { 'q', 'quit', 'clo', 'close', 'bd', 'bdelete', 'bw', 'bwipeout' }
  for _, name in ipairs(guarded) do
    vim.keymap.set('ca', name, function()
      if vim.fn.getcmdtype() == ':' and vim.fn.getcmdline() == name
        and state and vim.api.nvim_get_current_win() == state.src_win then
        return vim.api.nvim_replace_termcodes(
          '<C-u>lua vim.notify("Gpedit: close the preview first (:pclose) or (<leader>Gpc)", vim.log.levels.WARN)<CR>',
          true, false, true)
      end
      return name
    end, { expr = true, silent = true })
  end

  vim.api.nvim_create_user_command('Gpedit', gpedit, {
    nargs = '*',
    bang = true,
    complete = 'customlist,fugitive#EditComplete',
  })
end

function Gpedit_active()
  return state ~= nil
end

-- Fugitive defines :Gpedit from plugin/ files, which load before VimEnter,
-- so override it after that.
vim.api.nvim_create_autocmd('VimEnter', {
  once = true,
  callback = setup,
})
