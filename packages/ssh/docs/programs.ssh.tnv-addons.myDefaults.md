Applies personal defaults to `programs.ssh`. When enabled, it sets:

- `enableDefaultConfig` to `false`.
- `settings."*"`: `ForwardAgent`, `AddKeysToAgent`, `Compression`, keepalive, `HashKnownHosts`, `UserKnownHostsFile`, and the `ControlMaster`, `ControlPath` and `ControlPersist` settings.
