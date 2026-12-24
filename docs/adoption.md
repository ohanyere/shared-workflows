# Adopt in 15 minutes

1. In the first five minutes, choose a Go module and create risk:low, risk:medium and risk:high labels. Enable Actions and allow access to the public workflow repository. Wait for v1 before enabling external calls. Local CI exercises the checkout before publication.
2. Copy examples/caller-change-gate.yml into .github/workflows. Set directory to the module root. Keep workflow_dispatch and write-capable examples on protected refs. Never use pull_request_target to run PR code. Protect .github, policy, scanner configuration and ignore files with owner reviews.
3. In the last five minutes, open a docs PR. Inspect the checks and require the final gate job by its displayed name. Fork PRs compute risk without writing labels. The labeler uses paginated file changes, including old names. Sensitive paths and the 3,000-file API limit take high priority. Above 400 lines yields medium otherwise. Smaller changes are low. Author type plays no role.

For manifests/ provide policy/*.rego with main rules. The sample requires an owner label. Review Trivy exception IDs and expiry dates in .trivyignore. An explicit alternate file must exist. Use a public image reference or the local Dockerfile. To publish, edit the GHCR path in caller-build.yml and allow package writes only for trusted pushes.

Set `preview.enabled: true` under with to run scripts/preview.sh then scripts/smoke.sh in the module on one disposable runner. The sample binds loopback and stops its container after smoke. Supply project-specific hooks for preview-envs without granting PRs cluster credentials. The shared resource is platform.ohanyere.cv/v1alpha1 PreviewEnvironment with spec.owner or the agreed owner labels. No controller endpoint is assumed.

Precreate protected deployment environments with reviewers and branch restrictions. The deploy job checks OIDC availability and stops at the placeholder. Scope any future trust to the repository and environment. The self-test checks OIDC without attaching an environment.
