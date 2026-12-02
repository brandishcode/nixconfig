{
  writeShellApplication,
  nix,
}:

# Builds the neovim package with optional flags, e.g.:
#   nix run .#neovim-build -- --withLspTs_ls=true --withAiClaude=true
# Run it from the repository root, or set FLAKE to the flake path.
writeShellApplication {
  name = "neovim-build";
  runtimeInputs = [ nix ];
  text = ''
    flake="''${FLAKE:-$PWD}"
    supported="withLspTs_ls withAiClaude"

    expr_args=""
    for arg in "$@"; do
      case "$arg" in
        --*=*) ;;
        *)
          echo "expected --key=value, got: $arg" >&2
          exit 1
          ;;
      esac
      kv="''${arg#--}"
      key="''${kv%%=*}"
      val="''${kv#*=}"
      case " $supported " in
        *" $key "*) ;;
        *)
          echo "unknown flag: --$key (supported: $supported)" >&2
          exit 1
          ;;
      esac
      case "$val" in
        true | false) ;;
        *)
          echo "--$key must be true or false, got: $val" >&2
          exit 1
          ;;
      esac
      expr_args+="$key = $val; "
    done

    system=$(nix eval --raw --impure --expr builtins.currentSystem)

    nix build --impure --out-link nixbuild-neovim --print-out-paths --expr "
      let f = builtins.getFlake \"path:$flake\";
      in f.packages.\"$system\".neovim.override { $expr_args}
    "
  '';
}
