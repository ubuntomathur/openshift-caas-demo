#!/usr/bin/env bash
# Deploy the sample app to an OpenShift cluster (CaaS demo)
set -euo pipefail
NAMESPACE="${1:-caas-demo}"
echo ">> Creating namespace $NAMESPACE"
oc new-project "$NAMESPACE" 2>/dev/null || oc project "$NAMESPACE"
echo ">> Installing Helm chart"
helm upgrade --install sample-app ./helm/sample-app -n "$NAMESPACE"
echo ">> Waiting for rollout"
oc rollout status deployment/sample-app -n "$NAMESPACE" --timeout=180s
echo ">> Route:"
oc get route sample-app -n "$NAMESPACE" -o jsonpath='https://{.spec.host}{"\n"}'
