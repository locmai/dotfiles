# Sourced by every functional test. Meson sets DOTFILES_DIR; when a test is run
# directly (`tests/functional/nix/syntax.sh`) it falls back to the checkout root.
set -eu
DOTFILES_DIR="${DOTFILES_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)}"
cd "$DOTFILES_DIR"

nix_files() {
  git ls-files --cached --others --exclude-standard '*.nix'
}
