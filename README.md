# democicd

A small Go service for tracing one container image from build to Kubernetes.
`GET /` on port `8080` returns HTTP 200 with the body `Hello, World!`.

## GitHub checks

[GitHub Actions](.github/workflows/ci.yml) runs Go tests with the race detector
and coverage, lints the code, builds the binary and smoke-tests it over HTTP
on pull requests and pushes to `main`. These jobs run the binary directly.
The reusable Docker workflow and the AWS OIDC example require a manual
dispatch with `publish=true`. The AWS role ARN is a placeholder.

## GitLab example

[The sample pipeline](.gitlab-ci.yml) illustrates four ordered stages on
`main`. It uses example domains and includes no credentials or deployment state.

1. **Build.** Kaniko pushes a commit-tagged image to Harbor using the runner's
   Docker configuration. It records the digest in a dotenv artifact so the
   next three jobs receive the same `IMAGE_REF` (`repository@sha256:…`).
2. **Scan.** Trivy scans that digest and fails the job on fixable CRITICAL
   vulnerabilities. A failed scan blocks the signing stage.
3. **Sign.** Cosign signs the same digest with a key fetched from Vault.
4. **Deploy.** The job uses the GitLab Files API to update the image in
   [lab-cluster/democicd/deployment.yaml](https://github.com/abevz/platform-iac-gitops/blob/main/lab-cluster/democicd/deployment.yaml)
   on the target GitOps project's `main` branch. The
   [Argo CD Application](https://github.com/abevz/platform-iac-gitops/blob/main/lab-cluster/apps/democicd.yaml)
   watches `lab-cluster/democicd` at `HEAD` with automated sync to `demo-app`.

The [Kyverno policy](https://github.com/abevz/platform-iac-gitops/blob/main/lab-cluster/kyverno-policies/require-signed-images.yaml)
`require-image-signature` checks Cosign signatures for matching Harbor images
on Pods in `demo-app`. The signature alone provides no evidence of a Trivy
scan. This example produces no scan attestation.

[Deployment.yaml](Deployment.yaml) and [Service.yaml](Service.yaml) are local
examples of the same workload contract. Both resources are named `democicd`
in `demo-app`. The Service selects `app: democicd` and forwards port `80` to
`8080`. Replace the all-zero digest with a signed image and provision
`registry-creds` before use. Argo CD reads the separate GitOps manifests.

## Runner prerequisites

Use a Linux amd64 runner with trusted CA certificates, registry credentials
at `/dockerconfig/config.json` for Kaniko and a target `GITOPS_REPO_ID`.
Configure Vault JWT authentication for the scan, sign and deploy jobs,
including the Harbor credentials, signing key and GitOps token. Deploy also
accepts a protected `GITOPS_TOKEN_OVERRIDE`.

The public [runner policies](https://github.com/abevz/platform-iac-gitops/tree/main/lab-cluster/network-policies/gitlab-runner)
are a default-deny baseline. Running this pipeline requires job-specific
egress rules. Allow DNS and HTTPS to the services each job uses, including
redirects and registry authentication endpoints.

- GitLab for source, artifacts and the GitOps API, Harbor for image pulls,
  pushes and signatures, and Vault for credentials.
- The configured base image mirror or upstream registry, Alpine package
  repositories and Trivy database registries (`mirror.gcr.io`, `ghcr.io`).
- HashiCorp Releases (`releases.hashicorp.com`) for Vault, GitHub and its
  release asset hosts for Cosign, and the Sigstore transparency log (Rekor)
  for the default Cosign signing flow.

For restricted networks, prepare job images with the tools already installed,
adapt the download steps and mirror the databases internally. Runner image
pulls also require registry access from the nodes.
