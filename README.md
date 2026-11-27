# OpenShift CaaS Platform — Demo Project

A hands-on demo of a **Container-as-a-Service (CaaS)** workload on **Red Hat OpenShift**, built the way production telco-cloud platforms are run: a CNF-style sample application packaged with **Helm**, delivered continuously with **ArgoCD GitOps**, built by a **Tekton** pipeline, and persisted on **OpenShift Data Foundation (ODF / Ceph)** storage.

> **Sample project** built by **Vikas Mathur** — Cloud-Native Architect (GCP | GitOps | OpenShift | Kubernetes | Telco Cloud). The scenario uses **XYZ Company**, a completely fictional telecom operator invented for this demo. All code was written from scratch for learning and portfolio purposes — it contains no real employer's or client's files, data, names or configurations.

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

## How it works — step by step

```mermaid
flowchart LR
    A["1 · Push to Git"] --> B["2 · Tekton builds image"]
    B --> C["3 · ArgoCD syncs cluster"]
    C --> D["4 · OpenShift runs app"]
    D --> E["5 · ODF stores data"]
    E --> F["User opens the app"]
```

Full graphical walkthrough with explanations: **[docs/how-it-works.md](docs/how-it-works.md)**

## Repository layout

| Path | What it is |
|---|---|
| `helm/sample-app/` | Helm chart for the sample app — Deployment, Service, Route, PVC, NetworkPolicy |
| `gitops/application.yaml` | ArgoCD `Application` that deploys the chart and keeps it in sync |
| `tekton/pipeline.yaml` | Tekton Pipeline — git-clone → buildah image build → rollout restart |
| `storage/odf-pvc-check.yaml` | Smoke-test PVC to verify ODF/Ceph storage classes |
| `scripts/deploy.sh` | One-shot manual deploy with `oc` + `helm` |
| `docs/how-it-works.md` | Step-by-step graphical walkthrough of the whole flow |
| `docs/yaml-guide.md` | What every YAML file in the project does, in simple words |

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

## The scenario

**XYZ Company** (fictional) is a telecom operator that wants to run its
network-function workloads on a shared OpenShift CaaS platform instead of
per-team servers. This demo shows how XYZ's platform team would do it:
standard Helm packaging for every workload, GitOps delivery with ArgoCD,
Tekton pipelines for image builds, and ODF (Ceph) storage for stateful
apps — the standard building blocks of any production OpenShift platform.
