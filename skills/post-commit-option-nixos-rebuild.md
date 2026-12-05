| name | post-commit-option-nixos-rebuild |
|-|-|
| description | Use this skill when we have committed changes in `nixconfig` repository that has been verified. Trigger only when $NIXCONFIGURATION environment variables are set. Create command to switch to new nixos configuration. |


# Determining `nixconfig` repository.

Execute the `scripts/git-repository-name`, result should be `nixconfig`.

# Changes in the repository.

This is after all the changes have been committed from any mode (plan, interactive, etc).

# Repository is verified.

Execute the `scripts/nixos-rebuild-build` passing the argument `$NIXCONFIGURATION`, build should be successful.

# Once verified output the command in prompt.


```sh
sudo nixos-rebuild switch -p $(git rev-parse HEAD) --flake .#$NIXCONFIGURATION
```

# Copy command to clipboard

## For linux systems

Check $XDG_SESSION_TYPE

- if `wayland`, use `wl-copy` to copy command to clipboard
