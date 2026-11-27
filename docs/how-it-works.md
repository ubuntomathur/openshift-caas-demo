# How It Works — Step by Step

This page explains, in pictures, what the OpenShift CaaS demo does from the
moment a developer pushes code until a user opens the application.

## The full flow

```mermaid
flowchart TD
    A["STEP 1 · Developer pushes code / Helm chart<br/>to GitHub (this repo)"] --> B
    B["STEP 2 · Tekton Pipeline<br/>clone → buildah image build → rollout"] --> C
    C["STEP 3 · ArgoCD GitOps<br/>watches Git, syncs cluster, self-heals drift"] --> D
    D["STEP 4 · OpenShift runs the app<br/>Deployment → Service → Route (HTTPS)"] --> E
    E["STEP 5 · ODF / Ceph storage<br/>PVC keeps the app data safe"] --> F
    F["RESULT · User opens the app<br/>on the Route URL"]
    F -. "new change? push again" .-> A
```

## What each step does

### Step 1 — Developer pushes to Git
Every change starts in Git: application settings live in the Helm chart
(`helm/sample-app/`), so the repo is the single source of truth for what
should run on the cluster.

### Step 2 — Tekton builds the image
The Tekton Pipeline (`tekton/pipeline.yaml`) runs three tasks in order:

1. **git-clone** — fetch the code from this repo
2. **buildah** — build the container image and push it to the cluster's
   internal registry
3. **openshift-client** — restart the deployment so the new image rolls out

### Step 3 — ArgoCD keeps the cluster honest (GitOps)
The ArgoCD `Application` (`gitops/application.yaml`) continuously compares
the cluster with Git. If they differ — a chart change, or someone editing
the cluster by hand — ArgoCD syncs the cluster back to the Git state
(`prune` + `selfHeal` are on).

### Step 4 — OpenShift runs the app
The Helm chart creates, in the `caas-demo` namespace:

| Object | Job |
|---|---|
| Deployment | Runs 2 replicas (pods) of the app |
| Service | Stable internal address for the pods |
| Route | Public HTTPS URL (edge TLS) |
| NetworkPolicy | Only port 8080 traffic may reach the pods |

### Step 5 — ODF storage keeps data safe
The app mounts a PersistentVolumeClaim on **OpenShift Data Foundation**
(Ceph RBD block storage). Pods can restart or move nodes — the data stays.

### Result
The user opens the Route URL and uses the app. To change anything, push to
Git again — Steps 1–5 repeat automatically. That loop *is* GitOps.
