| name | build-neovim |
|-|-|
| description | Use skill when changes for `nixconfig` repository are related to `neovim` package. Trigger when `<repo path>/packages/neovim/**` where changed. Rebuild the neovim package and share the output path of build. |

# Repository

Only use when the `scripts/git-repository-name` returns `nixconfig`.

# <repo path>/packages/neovim/** changes

- Only use when all changes are made. If by agent ai (any mode, plan, interactive, etc.), wait for it to finish changes.
- If change is from a optional plugin, add the appropriate flags. Example: lsp.jdk17, etc.

## Note

Ignore if the new files are from new option that has not yet reflected in `scripts/build-neovim`.

# Rebuild the neovim package

Use the `scripts/build-neovim`.
