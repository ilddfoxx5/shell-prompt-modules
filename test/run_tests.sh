#!/usr/bin/env bash
# Checks syntax, parses the toml, and runs every file in test/cases.
set -eu

ROOT=$(cd "$(dirname "$0")/.." && pwd)
fail=0

echo "checking shell syntax"
for file in "$ROOT"/lib/*.sh "$ROOT"/bashrc-snippet.bash "$ROOT"/test/run_tests.sh; do
    if ! bash -n "$file"; then
        echo "syntax error: $file"
        fail=1
    fi
done

echo "parsing prompt.toml"
if ! python3 - "$ROOT/prompt.toml" <<'PY'
import sys

try:
    import tomllib
except ModuleNotFoundError:
    print("tomllib is unavailable, skipping the parse check")
    raise SystemExit(0)

with open(sys.argv[1], "rb") as handle:
    data = tomllib.load(handle)

for section in ("prompt", "colors", "git", "exit"):
    assert section in data, f"missing section {section}"
print("config looks fine")
PY
then
    fail=1
fi

echo "running cases"
for case_file in "$ROOT"/test/cases/*.sh; do
    [ -e "$case_file" ] || continue
    if ! bash "$case_file"; then
        echo "case failed: $(basename "$case_file")"
        fail=1
    fi
done

if [ "$fail" -ne 0 ]; then
    echo "checks failed"
    exit 1
fi

echo "all checks passed"
