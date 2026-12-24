#!/usr/bin/env bash
set -euo pipefail
if [[ -d manifests ]]; then
  compgen -G 'policy/*.rego' >/dev/null || { echo 'Missing policy/*.rego' >&2; exit 1; }
  conftest test --policy policy manifests
fi
