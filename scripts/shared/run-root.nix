{ pkgs, ... }:

pkgs.writeShellScriptBin "run-root" ''
   # Run a command as root, but only when not already root.
  run_root() {
    if [ "$(id -u)" -eq 0 ]; then
      "$@"
    else
      sudo "$@"
    fi
  }  
''
