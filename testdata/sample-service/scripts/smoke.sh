#!/usr/bin/env bash
set -euo pipefail
trap 'docker stop sample-preview' EXIT
curl -fsS --retry 5 --retry-connrefused --max-time 5 http://127.0.0.1:8080/readyz
