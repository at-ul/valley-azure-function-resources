#!/usr/bin/env bash
set -euo pipefail

source_dir="$(dirname "$BASH_SOURCE")/.."
venv_dir="$(mktemp -d)"
trap 'rm -rf "$venv_dir"' EXIT

python3 -m venv "$venv_dir"
"$venv_dir/bin/pip" -q install -r "$source_dir/requirements.txt"
"$venv_dir/bin/python" "$source_dir/scripts/codegen_tfc.py" --function-from-env --output-dir "$1"
