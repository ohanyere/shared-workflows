#!/usr/bin/env bash
set -euo pipefail
dry=false
if [[ ${1:-} == --dry-run ]]; then dry=true; shift; fi
version=${1:-}
part='(0|[1-9][0-9]*)'
[[ $# == 1 && "$version" =~ ^v$part\.$part\.$part$ ]] || { echo 'Expected vX.Y.Z' >&2; exit 1; }
major=${version%%.*}
awk -v tag="$version" '/^## / {show=($2==tag); next} show && NF {found=1} END {exit !found}' CHANGELOG.md ||
  { echo "Missing changelog entry for $version" >&2; exit 1; }
echo "Create $version at HEAD, move $major to $version and push both atomically"
if ! "$dry"; then
  git tag "$version" HEAD
  git tag -f "$major" "$version"
  git push --atomic origin "refs/tags/$version" "+refs/tags/$major"
fi
