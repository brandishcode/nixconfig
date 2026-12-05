| name | prepare-nixos-switch |
|-|-|
| description | Manually invoked (`/prepare-nixos-switch`) to verify the committed `nixconfig` configuration builds and to give the user the `nixos-rebuild switch` command for it. Requires `$NIXCONFIGURATION` to be set. |

Run these steps in order. Stop at the first failure and report it.

# 1. Check the environment

- `$NIXCONFIGURATION` must be set. If it is not, stop and tell the user.
- Run `~/.claude/skills/prepare-nixos-switch/scripts/git-repository-name` from the repository. The result must be `nixconfig`. If it is not, stop.

# 2. Check the commit is complete

- Run `git status --short`. If there are uncommitted or staged changes, stop and tell the user to commit them first. The switch command uses `git rev-parse HEAD`, so it would not include those changes.

# 3. Verify the build

- Run `~/.claude/skills/prepare-nixos-switch/scripts/nixos-rebuild-build "$NIXCONFIGURATION"` from the repository root.
- The build must succeed. If it fails, report the error output and do not output the switch command.

# 4. Output the switch command

Once the build has succeeded, show the user this command in the prompt. Do not run it, because it needs sudo:

```sh
sudo nixos-rebuild switch -p $(git rev-parse HEAD) --flake .#$NIXCONFIGURATION
```

# 5. Copy the command to the clipboard

Check `$XDG_SESSION_TYPE`:

- If it is `wayland`, copy the command with `wl-copy`, then confirm it with `wl-paste`.
- Otherwise, skip the copy and tell the user the clipboard was not set.
