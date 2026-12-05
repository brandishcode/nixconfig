Sets `IdentityFile` for `github.com` to the sops secret `git/ssh`.

Only takes effect with `myDefaults`, because the `github.com` block is set there. It is a dependency on git.
