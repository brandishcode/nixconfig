{ ... }:

# Builds the neovim package with optional flags, e.g.:
#   nix run .#build-neovim -- --lsp.ts_ls=true --lsp.jdk17=true --ai.claude=true --ai.copilot=true
#   nix run .#build-neovim -- --additionalNixvimModules=/path/to/module.nix
# --additionalNixvimModules takes a path to a file that evaluates to a nixvim module.
# Run it from the repository root, or set FLAKE to the flake path.
{
  perSystem =
    { pkgs, ... }:
    {
      packages.build-neovim = pkgs.writeShellApplication {
        name = "build-neovim";
        runtimeInputs = [
          pkgs.nix
          pkgs.coreutils
        ];
        text = ''
          flake="''${FLAKE:-$PWD}"
          supported="lsp.ts_ls lsp.jdk8 lsp.jdk17 ai.claude ai.copilot"

          declare -A groups=()
          extra=""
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
            if [ "$key" = additionalNixvimModules ]; then
              if [ -n "$extra" ]; then
                echo "--additionalNixvimModules given more than once" >&2
                exit 1
              fi
              if [ ! -f "$val" ]; then
                echo "--additionalNixvimModules must be an existing file, got: $val" >&2
                exit 1
              fi
              path=$(realpath -- "$val")
              case "$path" in
                *[\"\\\$\`]*)
                  echo "--additionalNixvimModules path must not contain quotes, backslashes, dollar signs or backticks: $path" >&2
                  exit 1
                  ;;
              esac
              extra="additionalNixvimModules = import \"$path\"; "
              continue
            fi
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
            group="''${key%%.*}"
            name="''${key#*.}"
            groups["$group"]+="$name = $val; "
          done

          expr_args="$extra"
          for group in "''${!groups[@]}"; do
            expr_args+="$group = { ''${groups[$group]}}; "
          done

          system=$(nix eval --raw --impure --expr builtins.currentSystem)

          nix build --impure --no-link --print-out-paths --expr "
            let f = builtins.getFlake \"path:$flake\";
            in f.packages.\"$system\".neovim.override { $expr_args}
          "
        '';
      };
    };
}
