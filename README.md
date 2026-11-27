# OpenShift CaaS Platform — Demo Project

A hands-on demo of a **Container-as-a-Service (CaaS)** workload on **Red Hat OpenShift**, built the way production telco-cloud platforms are run: a CNF-style sample application packaged with **Helm**, delivered continuously with **ArgoCD GitOps**, built by a **Tekton** pipeline, and persisted on **OpenShift Data Foundation (ODF / Ceph)** storage.

> Built and maintained by **Vikas Mathur** — Cloud-Native Architect (GCP | GitOps | OpenShift | Kubernetes | Telco Cloud), Capgemini Engineering. This is a personal demo project: it contains no employer or client data.

## Architecture

```
Developer ──push──▶ Git (this repo)
                      │
            ┌─────────┴──────────┐
            ▼                    ▼
     Tekton Pipeline        ArgoCD (GitOps)
     clone → buildah        syncs Helm chart
     → rollout                 │
            └─────────┬──────────┘
                      ▼
        OpenShift cluster (namespace: caas-demo)
        Deployment → Service → Route (edge TLS)
        PVC on ODF (ocs-storagecluster-ceph-rbd)
        NetworkPolicy restricting ingress
```

## Repository layout

| Path | What it is |
|---|---|
| `helm/sample-app/` | Helm chart for the sample app — Deployment, Service, Route, PVC, NetworkPolicy |
| `gitops/application.yaml` | ArgoCD `Application` that deploys the chart and keeps it in sync |
| `tekton/pipeline.yaml` | Tekton Pipeline — git-clone → buildah image build → rollout restart |
| `storage/odf-pvc-check.yaml` | Smoke-test PVC to verify ODF/Ceph storage classes |
| `scripts/deploy.sh` | One-shot manual deploy with `oc` + `helm` |

## Quick start

Prerequisites: an OpenShift 4.x cluster, `oc` and `helm` CLIs, and (for GitOps) the OpenShift GitOps operator.

**Option A — manual deploy**
```bash
oc login <cluster-url>
./scripts/deploy.sh caas-demo
```

**Option B — GitOps (recommended)**
```bash
oc apply -f storage/odf-pvc-check.yaml   # optional: verify ODF storage first
oc apply -f gitops/application.yaml      # ArgoCD deploys and self-heals the app
```

**CI pipeline**
```bash
oc apply -f tekton/pipeline.yaml
tkn pipeline start sample-app-pipeline \
  -p git-url=https://github.com/ubuntomathur/openshift-caas-demo.git \
  -w name=shared-workspace,claimName=<your-pvc> -n caas-demo
```

## Design notes

- **Bare-metal CaaS pattern** — the same building blocks used for 5G CNF onboarding: namespace isolation, NetworkPolicies, edge-terminated Routes, and RWO block storage from ODF (Ceph RBD).
- **GitOps first** — the cluster state is reconciled from Git by ArgoCD (`prune` + `selfHeal` on); manual changes are reverted automatically.
- **Everything as code** — chart values, pipeline and storage checks are all declarative YAML, reviewable in pull requests.

## Related experience

This demo mirrors production work: OpenShift CaaS platform design (HLD) for a European tier-1 operator's container platform, 5G Core CNF deployments on OpenShift, and multi-cluster lifecycle management with GitOps.
