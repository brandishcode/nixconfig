-- Helpers for floating windows and window/buffer validity checks.
local M = {}

-- True when `win` is a number and refers to a valid window.
function M.win_valid(win)
  return win ~= nil and vim.api.nvim_win_is_valid(win)
end

-- True when `buf` is a number and refers to a valid buffer.
function M.buf_valid(buf)
  return buf ~= nil and vim.api.nvim_buf_is_valid(buf)
end

return M
