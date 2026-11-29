#!/usr/bin/env bash
# Copies the addon into the game's AddOns folders.
# Usage: tools/deploy.sh [--dry-run] <addon-dir> [<flavor-root>]
#   <flavor-root>  a game flavor folder (the one holding Interface/AddOns). Default:
#                  ${PC_WOW_DIR:-/Applications/World of Warcraft}/_forever_ (required)
#                  and, if it exists, .../_retail_.
#   --dry-run      prints each file it would copy, as <root>/Interface/AddOns/<name>/<file>,
#                  sorted, and writes nothing.
# A real run mirrors the addon with rsync -a --delete (leaving out .DS_Store).
# Exit 2 (nothing written) for bad usage, a symlinked source, a symlink inside the
# source, a symlinked target, a source without <name>_Mainline.toc, or one with a
# plain <name>.toc (DR-001). Exit 1 for a missing source or flavor folder.
set -euo pipefail

usage() { echo "usage: $0 [--dry-run] <addon-dir> [<flavor-root>]" >&2; exit 2; }

dry=0
if [ "${1:-}" = "--dry-run" ]; then dry=1; shift; fi
case "${1:-}" in -*|"") usage ;; esac
[ $# -le 2 ] || usage

arg="${1%/}"
[ -n "$arg" ] || arg="/"
if [ -L "$arg" ]; then
  echo "error: $arg is a symlink; refusing to deploy from it" >&2
  exit 2
fi
if [ ! -d "$arg" ]; then
  echo "error: addon dir not found: $arg" >&2
  exit 1
fi

# Resolve to the real path so `.` and trailing slashes yield the true folder name.
src="$(cd -- "$arg" && pwd -P)"
name="$(basename "$src")"

# rsync --delete is destructive: never let it target the AddOns root or a non-addon folder.
case "$name" in
  ""|"."|".."|"/") echo "error: refusing unsafe addon folder name: '$name' (from $src)" >&2; exit 2 ;;
esac
if [ ! -f "$src/${name}_Mainline.toc" ]; then
  echo "error: $src has no ${name}_Mainline.toc; not an addon folder, refusing to deploy" >&2
  exit 2
fi
if [ -e "$src/$name.toc" ]; then
  echo "error: $src has a plain $name.toc, which Classic clients would load (DR-001); refusing" >&2
  exit 2
fi
link="$(find "$src" -type l -print -quit)"
if [ -n "$link" ]; then
  echo "error: $link is a symlink; refusing to deploy a tree with symlinks" >&2
  exit 2
fi

roots=()
if [ $# -eq 2 ]; then
  roots+=("${2%/}")
else
  wow="${PC_WOW_DIR:-/Applications/World of Warcraft}"
  if [ ! -d "$wow/_forever_" ]; then
    echo "error: game folder does not exist: $wow/_forever_" >&2
    exit 1
  fi
  roots+=("$wow/_forever_")
  [ -d "$wow/_retail_" ] && roots+=("$wow/_retail_")
fi

# Check every target before writing to any.
for root in "${roots[@]}"; do
  target="$root/Interface/AddOns/$name"
  if [ -L "$target" ]; then
    echo "error: $target is a symlink; refusing to deploy through it" >&2
    exit 2
  fi
  if [ "$dry" = 0 ] && [ ! -d "$root" ]; then
    echo "error: game folder does not exist: $root" >&2
    exit 1
  fi
done

for root in "${roots[@]}"; do
  target="$root/Interface/AddOns/$name"
  if [ "$dry" = 1 ]; then
    echo "Would deploy to: $target/"
    (cd "$src" && find . -type f ! -name '.DS_Store' | sed 's|^\./||' | LC_ALL=C sort) |
      while IFS= read -r f; do echo "$target/$f"; done
  else
    mkdir -p "$target"
    rsync -a --delete --exclude='.DS_Store' "$src/" "$target/"
    echo "Deployed to: $target/"
  fi
done
if [ "$dry" = 0 ]; then
  echo "Reminder: a new addon needs a client restart; existing addons only need /reload."
fi
