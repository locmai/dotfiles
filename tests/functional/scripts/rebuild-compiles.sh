source "$(dirname "$0")/../common.sh"
python3 -c 'import ast,sys; ast.parse(open(sys.argv[1]).read())' scripts/rebuild.py
