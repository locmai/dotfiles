source "$(dirname "$0")/../common.sh"
make -n check fmt update clean optimise >/dev/null
