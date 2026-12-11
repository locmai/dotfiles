# Functional tests: each test is a bash script, grouped into one subdirectory
# per suite (`meson test --suite nix`).
bash = find_program('bash')
test_env = environment()
test_env.set('DOTFILES_DIR', meson.project_source_root())

subdir('nix')
subdir('scripts')
subdir('make')

# Slow, evaluates every host: enable with `meson configure build -Dflake_check=enabled`
if get_option('flake_check').enabled()
  subdir('nix-slow')
endif
