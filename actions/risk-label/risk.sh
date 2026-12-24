#!/usr/bin/env bash
set -euo pipefail
# Read paginated PR file arrays, including old names on rename.
jq -sr '
  add as $files |
  [$files[] | (.filename, .previous_filename // empty) | ascii_downcase] as $paths |
  if ($files|length) >= 3000 or any($paths[]; test("(^|/)(infra|terraform|[.]github|migrations)/|secret|credential|password|token|(^|/)[.]env|[.](pem|key|p12)$|id_rsa"))
  then "risk:high"
  elif ([$files[].changes]|add) > 400 then "risk:medium"
  else "risk:low" end'
