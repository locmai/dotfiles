project(
  'dotfiles',
  version: '0.1.0',
  license: 'MIT',
  meson_version: '>=1.1',
)

# Meson wraps the existing Nix/Makefile workflow; it does not replace it.
# Activating the system itself stays with `make switch`.
py = find_program('python3')

rebuild = files('scripts/rebuild.py')

# Build targets: byte-compile the rebuild wrapper into the build dir.
custom_target(
  'rebuild-pyc',
  input: rebuild,
  output: 'rebuild.pyc',
  command: [py, '-c', 'import py_compile,sys; py_compile.compile(sys.argv[1], cfile=sys.argv[2], doraise=True)', '@INPUT@', '@OUTPUT@'],
  build_by_default: true,
)

subdir('tests')
