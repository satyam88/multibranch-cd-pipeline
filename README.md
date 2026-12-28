# multibranch-cd-pipeline

What runs in the cluster is what is written here. Argo CD reads this repo and applies it.
The application code is in [multibranch-ci-pipeline](https://github.com/satyam88/multibranch-ci-pipeline).

| Path | What it is |
|---|---|
| `charts/product-service` | Helm chart |
| `environments/dev`, `environments/pre-prod`, `environments/prod` | Image digest and settings of each environment |
| `argocd/values.yaml` | Helm values for installing Argo CD |
| `argocd/root-app.yaml` | The only file applied by hand; it installs everything in `argocd/apps` |
| `platform` | Helm values for SonarQube, Nexus and the GitHub runner |
| `policies` | Kyverno policy: only images signed by our CI may run |
| `infra/terraform` | VPC and EKS cluster |
| `scripts/set-image.sh` | Writes an image into one environment |

## Who changes what

- **dev**: CI starts `cd.yml`, which verifies the new signed image and commits its digest. A schedule is the backup. To start it by hand: `gh workflow run cd`.
- **pre-prod**: run the `promote` workflow with `pre-prod`, then review and merge its pull request.
- **prod**: run the `promote` workflow with `prod`, then review and merge its pull request.
- **rollback**: `git revert` the commit.

`promote` needs *Settings > Actions > General > Allow GitHub Actions to create and approve pull requests*.

## Install Argo CD

```bash
helm repo add argo https://argoproj.github.io/argo-helm
helm upgrade --install argocd argo/argo-cd --version 10.20.14 -n argocd --create-namespace -f argocd/values.yaml --wait
kubectl apply -f argocd/root-app.yaml
```

Using a fork? Change `satyam88` everywhere: `grep -rl satyam88 .`

## Install SonarQube, Nexus and the runner

Create the secrets `sonarqube` and `nexus` (namespace `tools`) and `github-runner` (namespace `arc-runners`) first.

```bash
kubectl apply -f platform/storageclass.yaml -f platform/sonarqube/postgres.yaml
helm repo add sonarqube https://SonarSource.github.io/helm-chart-sonarqube
helm repo add stevehipwell https://stevehipwell.github.io/helm-charts/
helm upgrade --install sonarqube sonarqube/sonarqube --version 2026.6.1001 -n tools -f platform/sonarqube/values.yaml
helm upgrade --install nexus stevehipwell/nexus3 --version 5.28.0 -n tools -f platform/nexus/values.yaml
helm upgrade --install arc oci://ghcr.io/actions/actions-runner-controller-charts/gha-runner-scale-set-controller --version 0.15.1 -n arc-systems --create-namespace
helm upgrade --install product-runner oci://ghcr.io/actions/actions-runner-controller-charts/gha-runner-scale-set --version 0.15.1 -n arc-runners -f platform/runner/values.yaml
```
