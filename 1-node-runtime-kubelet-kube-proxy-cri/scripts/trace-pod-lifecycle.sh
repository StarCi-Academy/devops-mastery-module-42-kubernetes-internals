#!/usr/bin/env bash
# trace-pod-lifecycle.sh
# Tail kubelet log on a kind worker node and filter for the 4 Pod lifecycle phases
# plus the 2 most common ContainerCreating failure modes.
#
# Usage: bash trace-pod-lifecycle.sh [NODE_NAME]
# Default node: k8s-internals-worker

set -euo pipefail

# Node name defaults to the first worker in the k8s-internals cluster
NODE=${1:-k8s-internals-worker}

echo "[trace-pod-lifecycle] tailing kubelet log on node: ${NODE}"
echo "[trace-pod-lifecycle] in a second terminal run: kubectl run probe-demo --image=nginx:1.25 --restart=Never"
echo ""

# exec into the kind node container and read kubelet systemd journal
# grep pattern covers:
#   PullImage          - phase 1: image download
#   RunPodSandbox      - phase 2: pause container created (network namespace holder)
#   StartContainer     - phase 3: application container started
#   prober             - phase 4: readiness/liveness probe evaluated
#   FailedMount        - failure: PV/CSI volume not attached
#   ErrImagePull       - failure: registry unreachable or wrong tag
docker exec -it "${NODE}" bash -c '
    journalctl -u kubelet -f --since "1 minute ago" \
        | grep -E "PullImage|RunPodSandbox|StartContainer|prober|FailedMount|ErrImagePull"
'
