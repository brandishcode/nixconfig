-- Helpers for managing windows: saving and restoring a tab's layout, and
-- opening floating windows. Nothing here keeps state; callers own the values.
local validators = require('tnv.validators')

local M = {}

-- nvim_open_win config for a rounded float centered in the editor.
-- `ratio` is the fraction of the editor width and height (default 0.8).
local function centered_opts(ratio)
  ratio = ratio or 0.8
  return {
    relative = 'editor',
    width = math.floor(vim.o.columns * ratio),
    height = math.floor(vim.o.lines * ratio),
    row = math.floor(vim.o.lines * (1 - ratio) / 2),
    col = math.floor(vim.o.columns * (1 - ratio) / 2),
    style = 'minimal',
    border = 'rounded',
  }
end

-- Show `state.buf` in a centered float, or focus `state.win` if it is already
-- open. `state` = { buf, win } is updated in place. When `state.buf` is missing
-- or invalid, a scratch buffer is created (bufhidden=hide) and `init()` is
-- called once with that buffer current, right after the float opens.
function M.show_float(state, init, ratio)
  if validators.win_valid(state.win) then
    vim.api.nvim_set_current_win(state.win)
    return
  end
  local created = false
  if not validators.buf_valid(state.buf) then
    state.buf = vim.api.nvim_create_buf(false, true)
    vim.bo[state.buf].bufhidden = 'hide'
    created = true
  end
  state.win = vim.api.nvim_open_win(state.buf, true, centered_opts(ratio))
  if created and init then
    init()
  end
end

-- Turn winlayout() into a tree whose leaves are indexes into `leaves`,
-- recording buffer and view for each window.
function M.snapshot(node, leaves)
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
    kids[i] = M.snapshot(child, leaves)
  end
  return { node[1], kids }
end

-- Recreate a tree produced by `snapshot`, starting from `win`.
-- Fills `out[leaf_index] = win`. Leaf buffers are restored when still valid.
function M.build(node, win, leaves, out)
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
    M.build(child, wins[i], leaves, out)
  end
end

-- Return the window that has 'previewwindow' set, or nil.
function M.find_preview_win()
  for _, win in ipairs(vim.api.nvim_list_wins()) do
    if vim.wo[win].previewwindow then
      return win
    end
  end
  return nil
end

-- Capture the current tab's layout so it can be restored with `restore_layout`.
-- Returns { src_win, src_leaf, tree, leaves, resize_cmd }; `src_win` is the
-- window that was current when capture ran.
function M.capture()
  local src_win = vim.api.nvim_get_current_win()
  local leaves = {}
  local tree = M.snapshot(vim.fn.winlayout(), leaves)
  local src_leaf
  for i, leaf in ipairs(leaves) do
    if leaf.win == src_win then
      src_leaf = i
    end
  end
  return {
    src_win = src_win,
    src_leaf = src_leaf,
    tree = tree,
    leaves = leaves,
    resize_cmd = vim.fn.winrestcmd(),
  }
end

-- Restore a layout saved by the caller. `saved` = { src_win, src_leaf, tree,
-- leaves, resize_cmd }, where `tree` and `leaves` come from `snapshot`.
-- `src_win` is made current again and its buffer is unlocked (winfixbuf off).
function M.restore_layout(saved)
  if not validators.win_valid(saved.src_win) then
    return
  end
  vim.wo[saved.src_win].winfixbuf = false
  vim.api.nvim_set_current_win(saved.src_win)

  local wins = {}
  M.build(saved.tree, saved.src_win, saved.leaves, wins)
  for i, leaf in ipairs(saved.leaves) do
    local win = wins[i]
    if validators.win_valid(win) then
      vim.api.nvim_win_call(win, function() vim.fn.winrestview(leaf.view) end)
    end
  end
  pcall(vim.cmd, saved.resize_cmd)

  if validators.win_valid(wins[saved.src_leaf]) then
    vim.api.nvim_set_current_win(wins[saved.src_leaf])
  end
end

-- Set or clear 'winfixbuf' on each valid window in `wins`.
function M.lock_wins(wins, locked)
  for _, win in ipairs(wins) do
    if validators.win_valid(win) then
      vim.wo[win].winfixbuf = locked
    end
  end
end

-- Typed :close / :quit / :bdelete / :bwipeout are refused while any registered
-- `blocked()` returns true for the current window. `message` is shown in that
-- case. Each caller adds its own check.
--
-- The check runs on CmdlineLeave and sets v:event.abort, which cancels the
-- command. It replaces an earlier abbreviation-based version: abbreviations
-- stopped firing for later :quit commands once one had been refused. Only the
-- exact command name is matched.
local close_names = {
  q = true, quit = true, clo = true, close = true,
  bd = true, bdelete = true, bw = true, bwipeout = true,
}
local close_guards = {}
local guards_installed = false

function M.guard_close(blocked, message)
  table.insert(close_guards, { blocked = blocked, message = message })
  if guards_installed then
    return
  end
  guards_installed = true
  vim.api.nvim_create_autocmd('CmdlineLeave', {
    group = vim.api.nvim_create_augroup('WinGuardClose', { clear = true }),
    callback = function()
      if vim.fn.getcmdtype() ~= ':' or not close_names[vim.fn.getcmdline()] then
        return
      end
      for _, guard in ipairs(close_guards) do
        if guard.blocked() then
          vim.cmd('let v:event.abort = 1')
          vim.schedule(function()
            vim.notify(guard.message, vim.log.levels.WARN)
          end)
          return
        end
      end
    end,
  })
end

return M
