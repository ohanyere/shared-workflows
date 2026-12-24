#!/usr/bin/env bash
set -euo pipefail
docker build -t sample:preview .
docker run --rm -d --name sample-preview -p 127.0.0.1:8080:8080 sample:preview
