---
name: package-install
description: Install packages on this Nix-managed system - never use brew/apt/pacman/etc., always update Nix configuration or use nix run
---

## Purpose

- Guide package installation on Nix-managed systems
- Prevent use of imperative package managers such as `brew`, `apt`, and `pacman`
- Keep system configuration reproducible

## Use when

- You need to install a package
- A command is missing
- You are setting up development tools or dependencies
- You are about to run `brew`, `apt`, or similar commands

## Critical rules

- NEVER run these commands: `brew`, `apt`, `apt-get`, `pacman`, `yum`, `dnf`
- Never run commands that imperatively change global system state

## Ephemeral usage for one-off commands

Use `nix run` for temporary or one-off package usage:

```sh
nix run nixpkgs#<package> -- <args>
```

Example:

```sh
nix run nixpkgs#cowsay -- "Hello"
```

## Permanent installation

Per-project:

1. Check the development shell configuration in `flake.nix`.
2. Add the package.
3. Reload the development shell.

Globally:

1. The OS configuration project is `~/projects/locmai/dotfiles` on both macOS and NixOS.
2. Find the right nix file to add the package:
    - `modules/cli/` for command-line tools, `modules/gui/` for applications
    - `base/` for packages every host needs
    - Each of those has `default.nix` for shared packages plus `darwin.nix` and `linux.nix` for platform-specific ones. Put a package in the platform file only when it does not build or make sense elsewhere
    - Consider system vs user package and stable vs unstable channel
    - If unclear, ask the user where the package should live
3. Add the package to the appropriate packages list.
4. Apply changes:
    - Run `make` in `~/projects/locmai/dotfiles`. That runs `make diff switch`, showing the closure diff before switching
    - Use `make switch host=<name>` to build a host other than the current one
    - The user may need to approve sudo or Touch ID authentication
