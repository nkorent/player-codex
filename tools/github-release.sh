#!/usr/bin/env bash
# Keeps every release's zip on GitHub (DR-013, 1.1.1): the tag "v<version>" gets a GitHub
# release titled "Player Codex <version>", its notes the tag's CHANGELOG section (the text
# tools/check-release.sh prints, which CurseForge gets too), its asset
# dist/PlayerCodex-<version>.zip, and a pre-release unless CF_RELEASE_TYPE is "release".
# Run again for the same tag, it replaces the asset and the notes.
# With --to-curseforge it fetches a release's zip and notes back from GitHub and uploads them
# to CurseForge through tools/curseforge-upload.sh, as "beta" for a pre-release and "release"
# otherwise: an upload on demand, with no build.
# Usage: tools/github-release.sh <tag>                   publish dist/PlayerCodex-<version>.zip
#        tools/github-release.sh --to-curseforge <tag>   upload that release's zip to CurseForge
# <tag> is v<major>.<minor>.<patch>; anything else is refused (exit 2) before any call.
# Env: GH_TOKEN (gh's token: the workflow's GITHUB_TOKEN), GITHUB_REPOSITORY ("owner/name",
#      set on every GitHub runner; without it gh takes the checkout's remote), CF_RELEASE_TYPE,
#      and for --to-curseforge what tools/curseforge-upload.sh needs (CF_API_KEY,
#      CF_GAME_VERSION, CF_PROJECT_ID). Needs gh (on GitHub's runners).
set -euo pipefail

usage() {
  echo "usage: $0 <tag>                   publish dist/PlayerCodex-<version>.zip as the tag's GitHub release"
  echo "       $0 --to-curseforge <tag>   upload that release's zip and notes to CurseForge"
}

mode=publish
if [ "${1:-}" = "--to-curseforge" ]; then
  mode=curseforge
  shift
fi
if [ $# -ne 1 ] || ! [[ "$1" =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  usage >&2
  exit 2
fi
tag="$1"
version="${tag#v}"
asset="PlayerCodex-$version.zip"
repo=()
if [ -n "${GITHUB_REPOSITORY:-}" ]; then repo=(--repo "$GITHUB_REPOSITORY"); fi

tmp="$(mktemp -d "${TMPDIR:-/tmp}/github-release.XXXXXX")"
trap 'rm -rf "$tmp"' EXIT

if [ "$mode" = curseforge ]; then
  gh release download "$tag" --pattern "$asset" --dir "$tmp" ${repo[@]+"${repo[@]}"}
  CF_CHANGELOG="$(gh release view "$tag" --json body --jq .body ${repo[@]+"${repo[@]}"})"
  if [ "$(gh release view "$tag" --json isPrerelease --jq .isPrerelease ${repo[@]+"${repo[@]}"})" = true ]; then
    CF_RELEASE_TYPE=beta
  else
    CF_RELEASE_TYPE=release
  fi
  export CF_CHANGELOG CF_RELEASE_TYPE
  exec tools/curseforge-upload.sh "$tmp/$asset"
fi

zip="dist/$asset"
[ -f "$zip" ] || { echo "github-release: $zip not found: build it first (tools/build.sh)" >&2; exit 1; }
tools/check-release.sh "$tag" > "$tmp/notes"
if [ "${CF_RELEASE_TYPE:-beta}" = release ]; then pre=--prerelease=false; else pre=--prerelease; fi

if gh release view "$tag" ${repo[@]+"${repo[@]}"} > /dev/null 2>&1; then
  gh release upload "$tag" "$zip" --clobber ${repo[@]+"${repo[@]}"}
  gh release edit "$tag" --title "Player Codex $version" --notes-file "$tmp/notes" "$pre" ${repo[@]+"${repo[@]}"}
else
  args=(--title "Player Codex $version" --notes-file "$tmp/notes" --verify-tag)
  if [ "$pre" = --prerelease ]; then args+=(--prerelease); fi
  gh release create "$tag" "$zip" "${args[@]}" ${repo[@]+"${repo[@]}"}
fi
echo "github-release: $tag published with $asset"
