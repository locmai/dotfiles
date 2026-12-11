source "$(dirname "$0")/../common.sh"
nix_files | xargs nix-instantiate --parse >/dev/null
