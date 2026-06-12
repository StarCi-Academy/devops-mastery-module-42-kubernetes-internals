#!/usr/bin/env bash
# call-apiserver-raw.sh — call apiserver REST endpoint directly with a bearer token
# Why: proves apiserver is a plain HTTP server; bypasses kubectl to show raw JSON
set -euo pipefail

# Create a short-lived token (1h) for the lab-reader ServiceAccount
# Why: use least-privilege SA token instead of admin kubeconfig — production pattern
TOKEN=$(kubectl create token lab-reader)

# Read the apiserver URL from current kubeconfig context
APISERVER=$(kubectl config view --minify -o jsonpath='{.clusters[0].cluster.server}')

echo "APISERVER=${APISERVER}  TOKEN_LENGTH=${#TOKEN}"

# -s: silent (no progress bar), -k: skip TLS verify (kind uses self-signed cert)
# Why: kind apiserver cert is signed by a local CA that the system trust store does not have
curl -sk -H "Authorization: Bearer ${TOKEN}" \
    "${APISERVER}/api/v1/namespaces/default/pods" \
    | jq '{
        count: (.items | length),
        kind:  .kind,
        resourceVersion: .metadata.resourceVersion
    }'
