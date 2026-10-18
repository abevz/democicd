# democicd

Minimal Go HTTP service used as the workload for a full signed CI/CD supply
chain, deployed into the [`platform-iac-gitops`](https://github.com/abevz/platform-iac-gitops)
GitOps repo.

## Pipeline

`.gitlab-ci.yml` runs the deploy path on every push to `main`:

1. **build** — Kaniko builds the image (no Docker daemon) and pushes it to
   a private Harbor registry.
2. **scan** — Trivy blocks the pipeline on any CRITICAL, fixable
   vulnerability in the image.
3. **sign** — Vault-issued short-lived credentials are used to cosign-sign
   the image by digest.
4. **deploy** — the pipeline commits the new image digest into the GitOps
   repo (`lab-cluster/democicd/deployment.yaml`), which ArgoCD then syncs to
   the cluster.

Every stage authenticates to Vault with a CI-issued JWT (OIDC-style) rather
than a long-lived secret; credentials are fetched per-job and never stored in
CI variables. Kyverno on the cluster enforces `require-signed-images`, so an
unsigned or unscanned image cannot be admitted even if the pipeline were
bypassed.

`.github/workflows/ci.yml` runs a separate, registry-agnostic check (test,
lint, build, smoke test, `docker build`) on GitHub for portability — it does
not push to the private Harbor registry or sign images.

## Repo contents

| Path | Purpose |
|---|---|
| `main.go` | The HTTP service itself |
| `Dockerfile` | Multi-stage build (Go builder → Alpine runtime) |
| `Deployment.yaml`, `Service.yaml` | Kubernetes manifests (mirrored into the GitOps repo for ArgoCD) |
| `.gitlab-ci.yml` | Build → scan → sign → deploy pipeline |
| `.github/workflows/ci.yml` | Test/lint/build check for GitHub |

## Related repos

- [`platform-iac-gitops`](https://github.com/abevz/platform-iac-gitops) —
  ArgoCD app-of-apps that deploys this service.
- [`platform-iac`](https://github.com/abevz/platform-iac) — cluster
  provisioning (OpenTofu + Ansible on Proxmox).


## Public example data

This public line preserves the order, author identities and dates of the existing public commits while rewriting environment-specific data. Paths are explicitly listed in PUBLIC-ALLOWLIST.txt. Internal domains, addresses, machine paths and contact values are replaced with documentation examples under example.com/example.internal and 192.0.2.0/24 or 198.51.100.0/24. No runtime secrets, key material, kubeconfig, state, saved plans or encrypted secret files are published.

Only the reviewed Go/Alpine patch/minor preparation is overlaid. Build/test jobs and Docker use Go 1.27.2. The module retains its Go 1.25.3 minimum; the existing golangci-lint 2.12.2 job stays on its original Go 1.25 line because it cannot decode Go 1.27 export data. No additional linter upgrade is included. Image publishing and the AWS OIDC example require a manual workflow dispatch with publish=true; ordinary pushes and pull requests only run local checks. The role ARN is a documentation placeholder. The unpublished local source-main commit is not part of this line.
