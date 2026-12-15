.POSIX:
.PHONY: default build diff switch update fmt check clean optimise test hooks

# Override with `make switch host=nixos` to build a different machine
host ?= $(shell hostname -s)

default: diff switch

hooks:
	git config core.hooksPath .githooks

build:
	DOTFILES_DIR='$(CURDIR)' ./scripts/rebuild.py build --flake '.#$(host)' --impure

diff: build
	nix run nixpkgs#dix -- \
		--verbose diff \
		/nix/var/nix/profiles/system ./result

switch:
	sudo DOTFILES_DIR='$(CURDIR)' ./scripts/rebuild.py switch --flake '.#$(host)' --impure

update:
	nix flake update

fmt:
	nix run nixpkgs#nixfmt-tree

check:
	nix flake check

clean:
	nix-collect-garbage --delete-old --log-format bar

optimise:
	nix store optimise

# Meson wraps the repo checks; run inside `nix develop` for meson and ninja
test:
	meson setup build --reconfigure >/dev/null 2>&1 || meson setup build
	meson compile -C build
	meson test -C build --print-errorlogs
