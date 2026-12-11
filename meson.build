project(
  'dotfiles',
  version: '0.1.0',
  license: 'MIT',
  meson_version: '>=1.1',
)

# Meson wraps the existing Nix/Makefile workflow; it does not replace it.
# Activating the system itself stays with `make switch`.
py = find_program('python3')
nix = find_program('nix', required: false)
nix_instantiate = find_program('nix-instantiate', required: false)
nixfmt = find_program('nixfmt', required: false)
make = find_program('make', required: false)
flake_check = get_option('flake_check')

nix_files = run_command(
  'git', 'ls-files', '--cached', '--others', '--exclude-standard', '*.nix',
  check: true,
  capture: true,
).stdout().strip().split('\n')
nix_files = files(nix_files)

rebuild = files('scripts/rebuild.py')

# Build targets: byte-compile the rebuild wrapper into the build dir.
custom_target(
  'rebuild-pyc',
  input: rebuild,
  output: 'rebuild.pyc',
  command: [py, '-c', 'import py_compile,sys; py_compile.compile(sys.argv[1], cfile=sys.argv[2], doraise=True)', '@INPUT@', '@OUTPUT@'],
  build_by_default: true,
)

# Fast, offline checks
test(
  'rebuild-py-compiles',
  py,
  args: ['-c', 'import ast,sys; ast.parse(open(sys.argv[1]).read())', rebuild],
  suite: 'scripts',
)

if nix_instantiate.found()
  test(
    'nix-syntax',
    nix_instantiate,
    args: ['--parse'] + nix_files,
    suite: 'nix',
  )
else
  warning('nix-instantiate not found, skipping nix-syntax test')
endif

if nixfmt.found()
  test(
    'nixfmt-check',
    nixfmt,
    args: ['--check'] + nix_files,
    suite: 'nix',
  )
else
  warning('nixfmt not found, skipping nixfmt-check test (use `nix develop`)')
endif

if make.found()
  test(
    'make-dry-run',
    make,
    args: ['-n', 'check', 'fmt', 'update', 'clean', 'optimise'],
    workdir: meson.project_source_root(),
    suite: 'make',
  )
endif

# Slow, evaluates every host: enable with `meson configure build -Dflake_check=enabled`
if flake_check.enabled()
  test(
    'nix-flake-check',
    nix,
    args: ['flake', 'check'],
    workdir: meson.project_source_root(),
    timeout: 3600,
    suite: 'nix-slow',
  )
endif
