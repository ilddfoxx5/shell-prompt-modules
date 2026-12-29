#!/usr/bin/env bash
# Checks that a long branch name gets shortened by the git segment.
set -eu

ROOT=$(cd "$(dirname "$0")/../.." && pwd)
# shellcheck source=/dev/null
. "$ROOT/lib/segments.sh"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cd "$tmp"
git init -q .
git checkout -q -b a-very-long-branch-name-for-testing

export PROMPT_CONFIG="$ROOT/prompt.toml"
out=$(__prompt_git)

case "$out" in
    *"~") ;;
    *) echo "expected a shortened branch name, got: $out"; exit 1 ;;
esac
