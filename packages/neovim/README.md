# Neovim

Configuration managed by nixvim

## Plugins used

- [nvim-lspconfig](https://github.com/neovim/nvim-lspconfig/)
- [nvim-web-devicons](https://github.com/nvim-tree/nvim-web-devicons)
- [colorizer](https://github.com/norcalli/nvim-colorizer.lua)
- [transparent.nvim](https://github.com/xiyaowong/transparent.nvim/)
- [nvim-cmp](https://github.com/hrsh7th/nvim-cmp)
- [cmp-nvim-lsp](https://github.com/hrsh7th/cmp-nvim-lsp/)
- [vim-fugitive](https://github.com/tpope/vim-fugitive/)
- [telescope.nvim](https://github.com/nvim-telescope/telescope.nvim)
- [undotree](https://github.com/mbbill/undotree/)
- [markview](https://github.com/OXY2DEV/markview.nvim/)
- [claudecode](https://github.com/coder/claudecode.nvim/)
- [agentic.nvim](https://github.com/carlos-algms/agentic.nvim) (optional, `ai.copilot`, uses the Copilot ACP provider)

## Custom (in-house) configuration

Not a third-party plugin: this is Lua and keymaps written in this repo (`packages/neovim/plugins/terminal/`) using only the Neovim API (`nvim_open_win`, `termopen`).

- **Floating terminal**: a single persistent shell shown in a floating window. Hiding it keeps the shell alive; reopening shows the same session. The shell is discarded when it exits.
  - `<leader>to` open (or focus if already open)
  - `<leader>th` hide
  - `<leader>ts` show again
  - In terminal mode: `<C-q>` hides it.
- **Gpedit preview** (`packages/neovim/plugins/fugitive/gpedit.lua`): overrides fugitive's `:Gpedit` so the preview always opens in a vertical split with a 50:50 width.
  - Other windows in the tab are closed; their buffers stay loaded (never deleted).
  - Closing the preview restores the previous window layout, buffers, cursor positions and sizes.
  - While the preview is open, the window that ran `:Gpedit` is protected: `:close`, `:quit`, `:bdelete` and `:bwipeout` on it are refused. Close the preview first.
  - `<leader>Gpv` prompts for `Gpedit` arguments (for example `HEAD:%` or a branch name) with completion.
  - `<leader>Gpc` closes the preview.
  - `<leader>tc` closes the tab, but is refused while a Gpedit preview is open.
- **Gdiff** (`packages/neovim/plugins/fugitive/gdiff.lua`): overrides fugitive's `:Gdiffsplit` and `:Gvdiffsplit` so the diff always opens in vertical splits, 50:50. Use the bang (`:Gdiffsplit!`, `:Gvdiffsplit!`) on an unmerged file for fugitive's 3-way conflict view.
  - Other windows in the tab are hidden; their buffers stay loaded. The previous layout is restored on close.
  - Diff windows are locked: `:close`, `:quit`, `:bdelete` and `:bwipeout` on one of them are refused. Close the whole diff at once.
  - `<leader>Gdo` opens a vertical diff of the current file.
  - In the `:Git` status buffer, `dd` and `dv` open the diff through the same override, so the same guards and `<leader>Gdc` apply.
  - `<leader>Gdc` closes all diff/conflict windows and restores the previous layout.
  - `<leader>tc` is refused while a diff is open.

#### Shared Lua helpers (`tnv` namespace)

Reusable helpers live in `packages/neovim/lua/tnv/` and are published on the runtimepath by `packages/neovim/lua/default.nix`. Every `*.lua` file in that directory is picked up automatically. Load them from any custom Lua with `require('tnv.<name>')`.

- `tnv.winmanagement`: `snapshot`, `build` and `find_preview_win` to save and restore a tab's window layout; `show_float(state, init, ratio)` to show a centered floating terminal-style buffer (or focus it if already open).
- `tnv.validators`: `win_valid` and `buf_valid` for window and buffer validity checks.

### Language servers

- [nixd](https://github.com/neovim/nvim-lspconfig/blob/master/doc/configs.md#nixd)
- [marksman](https://github.com/neovim/nvim-lspconfig/blob/master/doc/configs.md#marksman)
- [ts_ls](https://github.com/neovim/nvim-lspconfig/blob/master/doc/configs.md#ts_ls)
- [nvim-jdtls](https://codeberg.org/mfussenegger/nvim-jdtls) (optional, `lsp.jdk8` / `lsp.jdk17`; provides the `JdtShowLogs` and `JdtWipeDataAndRestart` commands; `lsp.jdk8` / `lsp.jdk17` add a JavaSE-1.8 / JavaSE-17 runtime; workspaces live in `~/.java_workspaces`, lombok is loaded as a Java agent)
