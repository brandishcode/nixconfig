| name | post-commit-option-nixos-rebuild |
|-|-|
| description | Use this skill when we have committed changes in `nixconfig` repository that has been verified. Open a terminal and paste in the nixos rebuild script. Trigger only when $TERM and $NIXCONFIGURATION environment variables are set. |


# Determining `nixconfig` repository.

Execute the `scripts/git-repository-name`, result should be `nixconfig`.

# Changes in the repository.

This is after all the changes have been committed from any mode (plan, interactive, etc).

# Repository is verified.

Execute the `scripts/nixos-rebuild-build` passing the argument `$NIXCONFIGURATION`, build should be successful.

# Open terminal with nixos rebuild script.

Open the terminal set in $TERM, and paste the script below:

```sh
sudo nixos-rebuild switch -p $(git rev-parse HEAD) --flake $NIXCONFIGURATION
```
