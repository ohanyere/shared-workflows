#!/usr/bin/env bash
set -euo pipefail
export GOMAXPROCS=2
install_cli() {
  local url="https://github.com/$1/releases/download/v$2" tmp
  tmp=$(mktemp -d)
  (
    cd "$tmp"
    curl -fsSLO --retry 2 "$url/$3"
    curl -fsSL --retry 2 "$url/${4}_${2}_checksums.txt" > checksums ||
      curl -fsSL --retry 2 "$url/checksums.txt" > checksums
    awk -v file="$3" '$2 == file {print}' checksums | sha256sum -c -
    tar -xzf "$3" -C "$(go env GOPATH)/bin" "$4"
  )
}
mkdir -p "$(go env GOPATH)/bin"
case "$1" in
  scan)
    install_cli gitleaks/gitleaks 8.24.3 gitleaks_8.24.3_linux_x64.tar.gz gitleaks
    install_cli aquasecurity/trivy 0.77.0 trivy_0.77.0_Linux-64bit.tar.gz trivy
    go install golang.org/x/vuln/cmd/govulncheck@v1.11.0
    ;;
  policy)
    install_cli open-policy-agent/conftest 0.60.0 conftest_0.60.0_Linux_x86_64.tar.gz conftest
    ;;
  *) exit 2 ;;
esac
