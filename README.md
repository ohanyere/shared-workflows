# shared-workflows

Reusable GitHub Actions for building, checking and releasing Go services.

## Motivation

Teams copy-pasted CI into each repository. Checks diverged as fixes reached only some services.

## Features

Use an 8-line caller workflow once the maintainer publishes v1.

```yaml
name: review
on: [pull_request]
permissions: {contents: read, pull-requests: write}
concurrency: {group: 'review-${{ github.ref }}', cancel-in-progress: true}
jobs:
  gate:
    uses: ohanyere/shared-workflows/.github/workflows/change-gate.yml@v1
    with: {directory: .}
```

Real classifier output from `bash scripts/fixtures.sh` follows.

```text
docs/intro.md 1 risk:low
terraform/main.tf 1 risk:high
```

## Architecture and trade-offs

Six callable workflows share two composite actions. The change gate runs lint, tests, policy checks and scanning before any label or optional preview. A final job evaluates the dependency results. Separate runners isolate jobs but increase startup time. The deployment workflow checks OIDC availability and contains a provider placeholder. The self-test uses a dry run without an environment or external deployment.

## Quick start

On Linux with Bash, Make, Git, jq, Go 1.25.5 or newer and a C compiler, run `make check test build` from the checkout. Install actionlint v1.7.7 and ShellCheck for `make lint`. Use `make run` and request `http://localhost:8080/readyz` in another terminal.

## Usage

Follow [adoption](docs/adoption.md) and [migration](docs/migration.md). Inputs below use their defaults unless marked required. All paths start at the caller root except the ignore file, which is relative to the module. Reserve `.shared/` for the public workflow checkout. No caller secrets or inheritance are required. GitHub supplies the scoped token automatically.

| Workflow | Inputs | Secrets and permissions |
|---|---|---|
| build.yml | directory = ., image required, push = false | GITHUB_TOKEN for GHCR login only on push, contents read and packages write |
| test-go.yml | directory = ., workflow-ref = v1 for external callers | checkout token, contents read |
| scan.yml | directory = ., image = empty, allowlist = .trivyignore | checkout token, contents read |
| change-gate.yml | scan inputs plus preview.enabled = false | contents read, pull-requests write for label only |
| deploy.yml | environment required, dry-run = false | contents read, id-token write, no stored provider key |
| release.yml | directory = ., dry-run = false, version = empty (dry run only) | contents read for validation, GITHUB_TOKEN with contents write for publication |

Buildx caches layers in Actions. Go caches use go.mod and go.sum. The gate runs formatting, vet, golangci-lint, race tests, Conftest for manifests, then scan. Gitleaks checks repository history. Trivy checks the filesystem and supplied image or builds the module Dockerfile locally. Without either, only the image check is omitted. Go modules also run govulncheck.

## How it behaves when things fail

Require the gate's **required** job in branch protection. A failed or cancelled dependency blocks merging, including preview or label failures. Optional jobs may skip. Cache misses rebuild. Unignored HIGH or CRITICAL vulnerabilities, detected secrets, reachable Go vulnerabilities, missing policies for manifests and failed tests block the gate. A missing changelog entry prevents release. Try `cd testdata/sample-service && bash ../../scripts/release.sh --dry-run v1.2.4` to see a rejection.

## Results

On Linux x86_64, `bash scripts/fixtures.sh` exercised eight risk cases and rejected two invalid releases. See [raw output](docs/evidence/offline.txt). See [Actions](https://github.com/ohanyere/shared-workflows/actions) for hosted runs.

## Limitations

No self-hosted runner management, GitHub App, cloud-specific deployment or monorepo graph analysis.

## Testing

Run `make lint test build` to validate workflow syntax, caller length and the Go sample. The hosted self-test exercises negative fixtures with `make e2e`, including a deliberately failing test, generated fake token, policy violation and vulnerable image. The sample preview binds only to runner loopback. No registry push or release is required.
