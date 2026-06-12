#!/usr/bin/env bash
# simulate-stuck-pod.sh
# Deploy a Pod with a nonexistent image to trigger ErrImagePull / ImagePullBackOff.
# This is the edge/failure demo for Luong 5: observe the ContainerCreating stuck state.
#
# Usage: bash simulate-stuck-pod.sh

set -euo pipefail

POD_NAME="stuck-demo"

echo "[simulate-stuck-pod] deploying Pod with nonexistent image nginx:this-tag-does-not-exist ..."
kubectl run "${POD_NAME}" \
    --image=nginx:this-tag-does-not-exist \
    --restart=Never

echo "[simulate-stuck-pod] waiting 5s then checking pod status ..."
sleep 5

# kubectl describe shows the event chain including ErrImagePull
kubectl describe pod "${POD_NAME}"

echo ""
echo "[simulate-stuck-pod] observe kubelet log on worker node for ErrImagePull:"
echo "  docker exec k8s-internals-worker bash -c 'journalctl -u kubelet --since \"1 minute ago\" | grep ErrImagePull'"
echo ""
echo "[simulate-stuck-pod] cleanup when done:"
echo "  kubectl delete pod ${POD_NAME}"
