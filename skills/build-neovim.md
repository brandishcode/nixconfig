| name | build-neovim |
|-|-|
| description | Use skill when changes for `nixconfig` repository are related to `neovim` package. Trigger when `<repo path>/packages/neovim/**` or `scripts/build-neovim.nix` were changed. Rebuild the neovim package and share the output path of build. |

# Repository

Only use when the `scripts/git-repository-name` returns `nixconfig`.

# Triggers

- `<repo path>/packages/neovim/**` changes.
- `<repo path>/scripts/build-neovim.nix` changes.

## Waiting for changes

- Only use when all changes are made. If by agent ai (any mode, plan, interactive, etc.), wait for it to finish changes.

## Note

Ignore if the new files are from new option that has not yet reflected in `scripts/build-neovim.nix`.

# Flags

Flags take the form `--key=true` or `--key=false`. A bare `--key` is rejected. Supported flags:

| Flag | Enables |
|-|-|
| `--lsp.ts_ls=true` | ts_ls language server (`packages/neovim/servers/ts_ls.nix`) |
| `--lsp.jdk8=true` | jdtls with a JavaSE-1.8 runtime |
| `--lsp.jdk17=true` | jdtls with a JavaSE-17 runtime |
| `--ai.claude=true` | claudecode plugin (`packages/neovim/plugins/claudecode.nix`) |
| `--ai.copilot=true` | agentic.nvim plugin, Copilot provider (`packages/neovim/plugins/agentic.nix`) |

If a change is in an optional server or plugin, pass its flag set to `true`. For example, a change to `servers/ts_ls.nix` needs `--lsp.ts_ls=true`. Any other flag is an error.

# Rebuild the neovim package

Run `scripts/build-neovim` from this skill's folder, with the flags above.

- Run it from the repository root, or set `FLAKE` to the flake path. The script builds `$PWD` by default.
- Example: `scripts/build-neovim --lsp.ts_ls=true --ai.claude=true`

# Output

- The script prints the store path of the build. Share that path.
- The script does not create a `nixbuild-neovim` symlink in the repository root.

# Failure

If the build fails, report the error output. Do not describe the build as successful.
