# democicd Helm chart

The chart runs the Go HTTP service as a standalone release. It creates a
Deployment and a ClusterIP Service named `democicd-<release>` in the release
namespace. The Service and both HTTP probes use the named port `http` on
container port 8080. The probes request `/`.

Use a separate namespace for this example. The GitLab pipeline updates an
image digest in a separate GitOps repository. Argo CD continues to read those
manifests. This chart neither adopts those resources nor installs their
network policies.

## Check the chart locally

Run from the repository root with Helm and kubeconform. These checks do not
require cluster access.

```sh
helm lint --strict chart/democicd
helm template demo chart/democicd --namespace demo-helm > rendered.yaml
kubeconform -strict -summary rendered.yaml
```

The example registry and all-zero digest are placeholders for rendering.
Before deploying, supply a signed image and verify its signature separately.
To inspect the manifests with your image, set `IMAGE_REPOSITORY` and
`IMAGE_DIGEST` in your shell and run

```sh
helm template demo chart/democicd --namespace demo-helm \
  --set-string image.repository="${IMAGE_REPOSITORY:?}" \
  --set-string image.digest="${IMAGE_DIGEST:?}" \
  --set 'imagePullSecrets[0].name=registry-creds'
```

Omit the last option for anonymous pulls. For authenticated pulls, provision
the referenced Secret in the release namespace. Keep credentials out of values.

## Values

| Key | Contract |
| --- | --- |
| `image.repository` | Lowercase registry and path without a scheme, tag or digest. An optional registry port is supported. |
| `image.digest` | `sha256:` followed by 64 lowercase hexadecimal digits. |
| `image.pullPolicy` | `IfNotPresent` (default), `Always` or `Never`. |
| `imagePullSecrets` | List of existing Secret name references. Defaults to an empty list. |
| `replicaCount` | Positive integer, default 1. |
| `service.port` | ClusterIP port from 1 to 65535, default 80. |
| `resources.requests`, `resources.limits` | Positive integer strings for CPU (cores or `m`) and memory (`Ki`, `Mi` or `Gi`). Keep requests within limits. |
