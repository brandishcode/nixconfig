Applies personal defaults to `programs.git`. When enabled, it sets:

- `sops.templates."gitconfig-extra"`, which sets `[user]` `name` and `email` from the sops secrets `git/name` and `git/email`.
- `programs.git.settings.init.defaultBranch` to `main`.
- `programs.git.includes` to include the generated `gitconfig-extra`.
- `programs.gh.enable` to `true`.
