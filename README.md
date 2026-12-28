# product-service-gitops

What runs in the cluster is what is written here. Argo CD reads this repo and applies it.
The application code is in [multibranch-ci-cd-gitops-pipeline](https://github.com/satyam88/multibranch-ci-cd-gitops-pipeline).

| Path | What it is |
|---|---|
| `charts/product-service` | Helm chart |
| `environments/dev`, `environments/prod` | Image digest and settings of each environment |
| `argocd/values.yaml` | Helm values for installing Argo CD |
| `argocd/root-app.yaml` | The only file applied by hand; it installs everything in `argocd/apps` |
| `platform` | Helm values for SonarQube, Nexus and the GitHub runner |
| `policies` | Kyverno policy: only images signed by our CI may run |
| `infra/terraform` | VPC and EKS cluster |
| `scripts/set-image.sh` | Writes an image into one environment |

## Who changes what

- **dev**: the CD workflow of `multibranch-ci-cd-gitops-pipeline` commits the new image digest.
- **prod**: run the `promote-to-prod` workflow, then review and merge its pull request.
- **rollback**: `git revert` the commit.

`promote-to-prod` needs *Settings > Actions > General > Allow GitHub Actions to create and approve pull requests*.

## Install Argo CD

```bash
helm repo add argo https://argoproj.github.io/argo-helm
helm upgrade --install argocd argo/argo-cd --version 10.20.14 -n argocd --create-namespace -f argocd/values.yaml --wait
kubectl apply -f argocd/root-app.yaml
```

Using a fork? Change `satyam88` everywhere: `grep -rl satyam88 .`
