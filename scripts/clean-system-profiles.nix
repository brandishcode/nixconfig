{ ... }:

{
  perSystem =
    { pkgs, ... }:
    let
      root_run = pkgs.callPackage ./shared/run-root.nix { };
    in
    {
      packages.clean-system-profiles = pkgs.writeShellScriptBin "clean-system-profiles" ''
        set -eu
        source "${root_run}/bin/run-root"

        PROFILES=/nix/var/nix/profiles/system-profiles
        KEEP_COMMITS=10
        GIT=${pkgs.git}/bin/git
        FIND=${pkgs.findutils}/bin/find
        SORT=${pkgs.coreutils}/bin/sort
        WC=${pkgs.coreutils}/bin/wc
        SED=${pkgs.gnused}/bin/sed
        GREP=${pkgs.gnugrep}/bin/grep
        COLLECT_GARBAGE=${pkgs.nix}/bin/nix-collect-garbage
        NIXOS_REBUILD=${pkgs.nixos-rebuild-ng}/bin/nixos-rebuild

        usage() {
          cat <<EOF
        Usage: clean-system-profiles [-n|--dry-run] [--gc] [-h|--help]

        Delete profiles in $PROFILES whose name is not one of the last
        $KEEP_COMMITS commits of the current repository (git rev-list -n $KEEP_COMMITS HEAD).

          -n, --dry-run  Only list what would be deleted; change nothing.
          --gc           Run nix-collect-garbage afterwards to free store paths.

        After deleting, runs nixos-rebuild boot --flake .#\$NIXCONFIGURATION to
        refresh the boot entries (requires NIXCONFIGURATION to be set).
          -h, --help     Show this help.

        Deletions run under sudo. Run from inside the nixconfig repository.
        EOF
        }

        die() {
          echo "clean-system-profiles: $*" >&2
          exit 1
        }

        dry_run=0
        gc=0
        while [ $# -gt 0 ]; do
          case "$1" in
            -n|--dry-run) dry_run=1 ;;
            --gc) gc=1 ;;
            -h|--help) usage; exit 0 ;;
            *) echo "clean-system-profiles: unknown argument: $1" >&2; usage >&2; exit 1 ;;
          esac
          shift
        done

        [ -d "$PROFILES" ] || die "$PROFILES does not exist"

        top=$($GIT rev-parse --show-toplevel 2>/dev/null) \
          || die "not inside a git repository; run from the nixconfig repository"

        keep=$($GIT -C "$top" rev-list -n "$KEEP_COMMITS" HEAD) \
          || die "could not list commits in $top"
        [ -n "$keep" ] || die "no commits found in $top"

        # Profile names: "<name>" and "<name>-N-link" both map to "<name>".
        names=$($FIND "$PROFILES" -mindepth 1 -maxdepth 1 -printf '%f\n' \
          | $SED -E 's/-[0-9]+-link$//' \
          | $SORT -u)

        kept=0
        to_delete=0
        for name in $names; do
          if printf '%s\n' "$keep" | $GREP -qxF "$name"; then
            kept=$((kept + 1))
            echo "keep:   $name"
            continue
          fi

          to_delete=$((to_delete + 1))
          generations=$($FIND "$PROFILES" -mindepth 1 -maxdepth 1 -name "$name-*-link" | $WC -l)
          if [ "$dry_run" -eq 1 ]; then
            echo "would delete: $name ($generations generations)"
          else
            echo "delete: $name ($generations generations)"
            run_root $FIND "$PROFILES" -mindepth 1 -maxdepth 1 \
              \( -name "$name" -o -name "$name-*-link" \) -exec rm -f {} +
          fi
        done

        echo
        echo "kept: $kept, $([ "$dry_run" -eq 1 ] && echo "would delete" || echo "deleted"): $to_delete"

        # Rebuild the boot entries so entries for deleted generations are removed.
        if [ "$dry_run" -eq 1 ]; then
          echo "would run: nixos-rebuild boot --flake .#\$NIXCONFIGURATION"
        else
          [ -n "''${NIXCONFIGURATION:-}" ] || die "NIXCONFIGURATION must be set to the host name"
          (cd "$top" && run_root $NIXOS_REBUILD boot --flake ".#$NIXCONFIGURATION")
        fi

        if [ "$gc" -eq 1 ]; then
          if [ "$dry_run" -eq 1 ]; then
            echo "would run: nix-collect-garbage"
          else
            run_root $COLLECT_GARBAGE
          fi
        elif [ "$dry_run" -eq 0 ]; then
          echo "note: store paths are only freed by garbage collection (nix-collect-garbage, or rerun with --gc)"
        fi
      '';
    };
}
