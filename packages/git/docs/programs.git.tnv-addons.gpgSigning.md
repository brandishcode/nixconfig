Signs commits with the gpg key. Adds the `signingkey` from the sops secret `git/signingkey` to `gitconfig-extra`, and sets `programs.git.signing` to OpenPGP with `signByDefault = true`.

Only takes effect with `myDefaults`, because the `gitconfig-extra` template is set there. It is a dependency on gnupg.
