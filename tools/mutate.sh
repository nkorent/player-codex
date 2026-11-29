#!/usr/bin/env bash
# Mutation runner: applies one deliberate bug at a time to a temp copy of the repo
# and reports whether the suite catches it (KILLED) or not (SURVIVED).
# Usage: tools/mutate.sh <file> <old> <new>
#        tools/mutate.sh --pattern <file> <lua-pattern> <replacement>
#        tools/mutate.sh --catalog spec/mutants.lua [ID ...]
# MUTATE_SPECS="spec/x_spec.lua ..." scopes each run to those specs (see tools/mutate.lua).
# See tools/mutate.lua for the details and spec/MUTATION_LOG.md for the results.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export PATH="$HOME/.luarocks/bin:/opt/homebrew/bin:$PATH"
command -v luarocks >/dev/null 2>&1 || { echo "error: luarocks not found" >&2; exit 2; }
command -v busted >/dev/null 2>&1 || { echo "error: busted not found" >&2; exit 2; }
eval "$(luarocks --lua-version=5.1 path)"
exec luajit "$ROOT/tools/mutate.lua" "$ROOT" "$@"
