| name | format-commit-message |
|-|-|
| description | Use this skill when doing a git commit message. Trgger skill when doing a git commit message. Depending on the repository apply apply specific format |

# Repositories

Get the repository name with `scripts/git-repository-name`.

## nixconfig

If repository name is `nixconfig`, follow the following formats:

- Use \[XXX\] where XXX is the "module" you have changed in the project.
- In case of "submodules", do \[XXX\]\[YYY\], example a plugin script change in Neovim will be \[neovim\]\[<plugin-name>\].
- If "module" or "submodule" cannot be decided do generic naming like: \[refactor\], \[cleanup\].
- If multiple changes applies, Do summary of commit following the format below.

```markdown
\[module1\] changes here for module1
\[module2\] changes here for module2
```
