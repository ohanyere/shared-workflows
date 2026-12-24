#!/usr/bin/env bash
set -euo pipefail
for file in examples/caller-*.yml; do
  awk 'END {print FILENAME, NR; exit (NR > 10)}' "$file"
  grep -q '@v1$' "$file"
done
for script in scripts/*.sh actions/*/*.sh testdata/sample-service/scripts/*.sh; do bash -n "$script"; done
echo 'Shell syntax OK'
