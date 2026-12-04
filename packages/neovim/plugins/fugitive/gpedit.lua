-- :Gpedit always opens the preview in a vertical split.
-- Other windows in the tab are closed (their buffers stay loaded/hidden) and
-- the previous layout is restored when the preview closes. The window that ran
-- :Gpedit is protected while the preview is open.

-- state = { src_win, src_leaf, preview_win, tree, leaves, resize_cmd } | nil
local state = nil

-- Turn winlayout() into a tree whose leaves are indexes into `leaves`,
-- recording buffer and view for each window.
local function snapshot(node, leaves)
  if node[1] == 'leaf' then
    local win = node[2]
    table.insert(leaves, {
      win = win,
      buf = vim.api.nvim_win_get_buf(win),
      view = vim.api.nvim_win_call(win, function() return vim.fn.winsaveview() end),
    })
    return { 'leaf', #leaves }
  end
  local kids = {}
  for i, child in ipairs(node[2]) do
    kids[i] = snapshot(child, leaves)
  end
  return { node[1], kids }
end

-- Recreate the saved tree starting from `win`, filling `out[leaf_index] = win`.
local function build(node, win, leaves, out)
  if node[1] == 'leaf' then
    local leaf = leaves[node[2]]
    if vim.api.nvim_buf_is_valid(leaf.buf) then
      vim.api.nvim_win_set_buf(win, leaf.buf)
    end
    out[node[2]] = win
    return
  end

  local split = node[1] == 'row' and 'rightbelow vsplit' or 'rightbelow split'
  local wins = { win }
  for i = 2, #node[2] do
    vim.api.nvim_set_current_win(wins[i - 1])
    vim.cmd(split)
    wins[i] = vim.api.nvim_get_current_win()
  end
  for i, child in ipairs(node[2]) do
    build(child, wins[i], leaves, out)
  end
end

local function restore()
  local s = state
  if not s then
    return
  end
  state = nil

  if not vim.api.nvim_win_is_valid(s.src_win) then
    return
  end
  vim.wo[s.src_win].winfixbuf = false
  vim.api.nvim_set_current_win(s.src_win)

  local wins = {}
  build(s.tree, s.src_win, s.leaves, wins)
  for i, leaf in ipairs(s.leaves) do
    local win = wins[i]
    if win and vim.api.nvim_win_is_valid(win) then
      vim.api.nvim_win_call(win, function() vim.fn.winrestview(leaf.view) end)
    end
  end
  pcall(vim.cmd, s.resize_cmd)

  if wins[s.src_leaf] and vim.api.nvim_win_is_valid(wins[s.src_leaf]) then
    vim.api.nvim_set_current_win(wins[s.src_leaf])
  end
end

local function find_preview_win()
  for _, win in ipairs(vim.api.nvim_list_wins()) do
    if vim.wo[win].previewwindow then
      return win
    end
  end
  return nil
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

  local src_win = vim.api.nvim_get_current_win()
  local leaves = {}
  local tree = snapshot(vim.fn.winlayout(), leaves)
  local src_leaf
  for i, leaf in ipairs(leaves) do
    if leaf.win == src_win then
      src_leaf = i
    end
  end
  local resize_cmd = vim.fn.winrestcmd()

  -- Hide other windows; nvim's default 'hidden' keeps their buffers loaded.
  pcall(vim.cmd, 'silent only')

  local ok, err = pcall(vim.cmd, vim.fn['fugitive#Open']('pedit', 0, 'vertical', opts.args))
  if not ok then
    vim.api.nvim_err_writeln(tostring(err))
  end

  state = {
    src_win = src_win,
    src_leaf = src_leaf,
    preview_win = find_preview_win(),
    tree = tree,
    leaves = leaves,
    resize_cmd = resize_cmd,
  }

  if not state.preview_win then
    restore()
    return
  end

  -- Only the source and preview windows remain, so equalizing gives a 50:50 split.
  vim.cmd('wincmd =')
  vim.api.nvim_set_current_win(src_win)
  vim.wo[src_win].winfixbuf = true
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
          '<C-u>lua vim.notify("Gpedit: close the preview first (:pclose)", vim.log.levels.WARN)<CR>',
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
