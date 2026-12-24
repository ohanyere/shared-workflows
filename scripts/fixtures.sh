#!/usr/bin/env bash
set -euo pipefail
root=$PWD
logs=$root/docs/evidence/fixtures
mkdir -p "$logs"
sample=$root/testdata/sample-service
risk() {
  actual=$(printf '[{"filename":"%s","changes":%d}]' "$1" "$2" | bash actions/risk-label/risk.sh)
  echo "$1 $2 $actual"
  [[ "$actual" == "risk:$3" ]]
}
risk docs/intro.md 1 low
risk terraform/main.tf 1 high
risk infra/main.yml 500 high
risk migrations/init.sql 1 high
risk .github/workflows/build.yml 1 high
risk app/secrets.json 1 high
risk main.go 400 low
risk main.go 401 medium

expect_failure() {
  local name=$1 code=$2 pattern=$3 status=0
  shift 3
  "$@" > "$logs/$name.txt" 2>&1 || status=$?
  [[ "$status" == "$code" ]] && grep -Eq "$pattern" "$logs/$name.txt" || {
    echo "Unexpected result for $name ($status)" >&2
    exit 1
  }
  echo "Rejected $name ($status)"
}
cd "$sample"
bash "$root/scripts/release.sh" --dry-run v1.2.3 | tee "$logs/release.txt"
grep -q 'Create v1.2.3 at HEAD, move v1 ' "$logs/release.txt"
expect_failure missing 1 'Missing changelog' bash "$root/scripts/release.sh" --dry-run v1.2.4
expect_failure malformed 1 'Expected vX' bash "$root/scripts/release.sh" --dry-run v1.02.3
if [[ ${1:-} != full ]]; then exit 0; fi

work=$(mktemp -d)
cp -R "$sample/." "$work/"
cd "$work"
git init -q -b fixture-fail
git config user.email fixture@example.invalid
git config user.name fixture
echo 'func TestBroken(t *testing.T) { t.Fatal("fixture failure") }' >> main_test.go
git add .
git commit -qm 'Fail the race suite'
expect_failure race 1 'FAIL: TestBroken' bash "$root/scripts/test-go.sh"
echo 'kind: ConfigMap' > manifests/service.yaml
expect_failure policy 1 'missing owner' bash "$root/scripts/policy.sh"
scan=$root/scripts/scan.sh
fake="ghp_$(openssl rand -base64 27 | tr '+/' 'AZ')"
printf 'token=%s\n' "$fake" > leak.txt
git add leak.txt
git commit -qm 'Synthetic secret'
status=0
bash "$scan" secrets . > "$work/redacted" 2>&1 || status=$?
if grep -Fq "$fake" "$work/redacted"; then echo 'redaction failed'; exit 1; fi
[[ "$status" == 42 ]]
grep -qi 'leaks found' "$work/redacted"
cp "$work/redacted" "$logs/gitleaks.txt"
expect_failure vulnerable 42 'HIGH|CRITICAL' bash "$scan" image alpine:3.12.0
