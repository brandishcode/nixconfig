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

Not a third-party plugin: this is Lua and keymaps written in this repo (`packages/neovim/plugins/terminal.nix`) using only the Neovim API (`nvim_open_win`, `termopen`).

- **Floating terminal**: a single persistent shell shown in a floating window. Hiding it keeps the shell alive; reopening shows the same session. The shell is discarded when it exits.
  - `<leader>to` open (or focus if already open)
  - `<leader>th` hide
  - `<leader>ts` show again
  - In terminal mode: `<C-q>` hides it, `<Esc><Esc>` leaves terminal mode

### Language servers

- [nixd](https://github.com/neovim/nvim-lspconfig/blob/master/doc/configs.md#nixd)
- [marksman](https://github.com/neovim/nvim-lspconfig/blob/master/doc/configs.md#marksman)
- [ts_ls](https://github.com/neovim/nvim-lspconfig/blob/master/doc/configs.md#ts_ls)
- [nvim-jdtls](https://codeberg.org/mfussenegger/nvim-jdtls) (optional, `lsp.jdk8` / `lsp.jdk17`; provides the `JdtShowLogs` and `JdtWipeDataAndRestart` commands; `lsp.jdk8` / `lsp.jdk17` add a JavaSE-1.8 / JavaSE-17 runtime; workspaces live in `~/.java_workspaces`, lombok is loaded as a Java agent)
