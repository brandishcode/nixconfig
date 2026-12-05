-- :Gdiffsplit and :Gvdiffsplit always open the diff in vertical splits.
-- Other windows in the tab are hidden (their buffers stay loaded) and the
-- previous layout is restored by Gdiff_close (<leader>Gdc). Diff windows are
-- locked: closing one on its own is refused, so the diff is closed as a whole.
-- Merge conflicts: use :Gdiffsplit! / :Gvdiffsplit! for fugitive's 3-way view.

local winmanagement = require('tnv.winmanagement')
local validators = require('tnv.validators')

-- diff_state = { src_win, src_leaf, tree, leaves, resize_cmd, wins } | nil
-- `wins` holds every window that had 'diff' set after the command ran.
local diff_state = nil

local function is_diff_win(win)
  return diff_state ~= nil and vim.tbl_contains(diff_state.wins, win)
end

-- Restore the layout saved before the diff opened. One diff window survives as
-- the anchor (the original window if it is still there, otherwise any remaining
-- diff window). restore_layout puts the saved buffers back around it.
local function close()
  local s = diff_state
  if not s then
    return
  end
  -- Clear the state first so the guards and WinClosed below do not re-enter.
  diff_state = nil
  local live = vim.tbl_filter(validators.win_valid, s.wins)
  winmanagement.lock_wins(live, false)
  local anchor = validators.win_valid(s.src_win) and s.src_win or live[1]
  if not anchor then
    return
  end
  for _, win in ipairs(live) do
    vim.wo[win].diff = false
    if win ~= anchor then
      pcall(vim.api.nvim_win_close, win, true)
    end
  end
  s.src_win = anchor
  winmanagement.restore_layout(s)
end

-- fugitive's status-buffer keys (dd, dv, dh, ds) run `Gedit` and may open
-- another window on the status buffer (BlurStatus) before they call the diff
-- command. Capturing the layout after that records duplicate or missing
-- windows, so each key is wrapped: the layout is captured on the keypress and
-- then fugitive's own mapping runs. The status buffer is kept loaded
-- (bufhidden=hide; fugitive uses delete) so it can be put back on close.
-- `status_snapshot` = { at, saved } | nil, consumed by diffsplit.
local STATUS_DIFF_KEYS = { 'dd', 'dv', 'dh', 'ds' }
local SNAPSHOT_MAX_AGE_NS = 2e9
local status_snapshot = nil

-- The window can change in between (fugitive's Gedit replaces the status
-- window), so only the age of the snapshot is checked.
local function take_status_snapshot()
  local s = status_snapshot
  status_snapshot = nil
  if s and vim.uv.hrtime() - s.at < SNAPSHOT_MAX_AGE_NS then
    return s.saved
  end
  return nil
end

-- Replace the buffer-local status keys in `buf` with wrappers around fugitive's
-- own mappings. Each wrapper captures the layout and then replays the original
-- rhs, which fugitive resolves to its script-local StageDiff.
-- maparg() keeps fugitive's `<SID>` unresolved, and it only resolves inside
-- fugitive's own script, so the rhs is rewritten to the script's `<SNR>` prefix.
local function fugitive_snr()
  for _, s in ipairs(vim.fn.getscriptinfo()) do
    if s.name:match('autoload/fugitive%.vim$') then
      return s.sid
    end
  end
  return nil
end

local function wrap_status_keys(buf)
  local sid = fugitive_snr()
  if not sid then
    return
  end
  vim.bo[buf].bufhidden = 'hide'
  for _, lhs in ipairs(STATUS_DIFF_KEYS) do
    local orig = vim.fn.maparg(lhs, 'n', false, true)
    if orig.buffer == 1 and orig.rhs and orig.rhs ~= '' then
      local rhs = (orig.rhs:gsub('<SID>', ('<SNR>%d_'):format(sid)))
      local keys = vim.api.nvim_replace_termcodes(rhs, true, false, true)
      vim.keymap.set('n', lhs, function()
        if not diff_state then
          status_snapshot = {
            at = vim.uv.hrtime(),
            saved = winmanagement.capture(),
          }
        end
        vim.schedule(function()
          vim.api.nvim_feedkeys(keys, 'nx', false)
        end)
      end, { buffer = buf, silent = true, desc = 'Gdiff: ' .. lhs })
    end
  end
end

local function diffsplit(autodir, bang, args)
  local had_diff = diff_state ~= nil
  -- A snapshot taken while a diff was open describes that diff, not the layout
  -- before it, so it is only used when no diff was open.
  local snapshot = take_status_snapshot()

  -- Re-running while a diff is open: restore first so the capture is clean.
  close()

  local saved = (not had_diff and snapshot) or winmanagement.capture()

  -- Hide other windows; nvim's default 'hidden' keeps their buffers loaded.
  pcall(vim.cmd, 'silent only')

  -- fugitive#Diffsplit returns an Ex command string. Its second argument is the
  -- bang: it keeps focus on the working window and selects the 3-way view for
  -- unmerged files (:Gdiffsplit! / :Gvdiffsplit!).
  local ok, err = pcall(function()
    vim.cmd(vim.fn['fugitive#Diffsplit'](autodir, bang and 1 or 0, 'vertical', args))
  end)
  if not ok then
    vim.api.nvim_err_writeln(tostring(err))
  end

  local wins = {}
  for _, win in ipairs(vim.api.nvim_list_wins()) do
    if vim.wo[win].diff then
      table.insert(wins, win)
    end
  end

  if #wins == 0 then
    winmanagement.restore_layout(saved)
    return
  end

  saved.wins = wins
  diff_state = saved

  -- Only the diff windows remain, so equalizing gives a 50:50 split.
  vim.cmd('wincmd =')
  winmanagement.lock_wins(wins, true)
  if validators.win_valid(saved.src_win) then
    vim.api.nvim_set_current_win(saved.src_win)
  end
end

function Gdiff_close()
  close()
end

function Gdiff_active()
  return diff_state ~= nil
end

local function setup()
  local group = vim.api.nvim_create_augroup('GdiffLayout', { clear = true })

  vim.api.nvim_create_autocmd('FileType', {
    group = group,
    pattern = 'fugitive',
    callback = function(ev)
      -- Deferred so fugitive sets up its own buffer-local keys first.
      vim.schedule(function()
        if vim.api.nvim_buf_is_valid(ev.buf) and vim.b[ev.buf].fugitive_type == 'index' then
          wrap_status_keys(ev.buf)
        end
      end)
    end,
  })

  -- A diff window closed by a path that bypasses the guards (for example
  -- <C-w>c or :only) restores the layout too, so no half-diff is left behind.
  vim.api.nvim_create_autocmd('WinClosed', {
    group = group,
    callback = function(ev)
      local id = tonumber(ev.match)
      if diff_state and vim.tbl_contains(diff_state.wins, id) then
        vim.schedule(close)
      end
    end,
  })

  -- Closing one diff window on its own is refused (:q, :quit, QuitPre).
  vim.api.nvim_create_autocmd('QuitPre', {
    group = group,
    callback = function()
      if is_diff_win(vim.api.nvim_get_current_win()) then
        error('Gdiff: close the diff with <leader>Gdc')
      end
    end,
  })

  winmanagement.guard_close(function()
    return is_diff_win(vim.api.nvim_get_current_win())
  end, 'Gdiff: close the diff first (<leader>Gdc)')

  vim.api.nvim_create_user_command('Gdiffsplit', function(opts)
    diffsplit(true, opts.bang, opts.args)
  end, {
    nargs = '*',
    bang = true,
    complete = 'customlist,fugitive#EditComplete',
  })

  vim.api.nvim_create_user_command('Gvdiffsplit', function(opts)
    diffsplit(false, opts.bang, opts.args)
  end, {
    nargs = '*',
    bang = true,
    complete = 'customlist,fugitive#EditComplete',
  })
end

-- Fugitive defines :Gdiffsplit and :Gvdiffsplit from plugin/ files, which load
-- before VimEnter, so override them after that.
vim.api.nvim_create_autocmd('VimEnter', {
  once = true,
  callback = setup,
})
