| name | format-commit-message |
|-|-|
| description | Use when writing a git commit message. Applies the commit message format for the repository, such as `nixconfig`. |

# Repositories

Get the repository name by running `~/.claude/skills/format-commit-message/scripts/git-repository-name` from the repository.

## Trailers

Put any trailer, such as `Co-Authored-By`, as the last lines of the message, after a blank line.

## Other repositories

If the repository is not `nixconfig`, follow the style of its recent `git log`, or ask the user before committing.

## nixconfig

Message shape: a subject line, a blank line, then an optional body.

- Use plain brackets, such as `[skills]`. Do not escape them with backslashes.
- Keep the subject line to 72 characters or fewer.
- Take module names from existing directories or the recent `git log`, so names like `skills`, `neovim` and `home-manager` stay consistent.
- Use `[module]` for the subject tag, and `[module][submodule]` for submodules. For example, a plugin script change in Neovim is `[neovim][<plugin-name>]`.
- The subject tag is the module of the main change.
- If the module or submodule cannot be decided, use a generic name such as `[refactor]` or `[cleanup]`.
- If several modules changed, the subject tags the main module, and the body has one line per module:

```gitcommit
[module1] changes here for module1
[module2] changes here for module2
```
