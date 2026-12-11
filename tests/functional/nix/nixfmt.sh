source "$(dirname "$0")/../common.sh"
nix_files | xargs nixfmt --check
