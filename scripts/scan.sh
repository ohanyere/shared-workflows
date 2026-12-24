#!/usr/bin/env bash
set -euo pipefail
case "$1" in
  secrets) exec gitleaks git --redact=100 --no-banner --exit-code 42 "$2" ;;
  fs|image)
    [[ -n "$2" && "$2" != -* ]] || exit 2
    ignore=${IGNORE:-.trivyignore}
    args=()
    if [[ "$ignore" != .trivyignore || -e "$ignore" ]]; then
      test -f "$ignore"
      args=(--ignorefile "$ignore")
    fi
    exec trivy "$1" --scanners vuln --severity HIGH,CRITICAL --exit-code 42 \
      "${args[@]}" --skip-dirs .shared "$2" ;;
  *) exit 2 ;;
esac
