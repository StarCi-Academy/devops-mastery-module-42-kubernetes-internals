#!/usr/bin/env bash
# deploy-1000-services.sh
# Spawn COUNT dummy ClusterIP Services all pointing at selector app=web.
# Purpose: generate enough iptables/IPVS rules to observe O(n) vs O(1) scale difference.
#
# Usage: bash deploy-1000-services.sh [COUNT]
# Default COUNT: 1000

set -euo pipefail

# allow caller to override count for quick smoke-test (e.g. COUNT=10 bash deploy-1000-services.sh)
COUNT=${1:-1000}

echo "[deploy-1000-services] creating ${COUNT} dummy Services targeting selector app=web ..."

for i in $(seq 1 "${COUNT}"); do
    # apply each Service inline; redirect stdout to keep output readable
    cat <<EOF | kubectl apply -f - >/dev/null
apiVersion: v1
kind: Service
metadata:
    # unique name per iteration; same selector so every Service shares the same Endpoints
    name: dummy-${i}
spec:
    selector:
        app: web
    ports:
        - port: 80
          targetPort: 80
EOF
done

echo "[deploy-1000-services] created ${COUNT} Services"
echo "[deploy-1000-services] now compare rule counts:"
echo "  iptables: docker exec k8s-internals-worker iptables -t nat -L KUBE-SERVICES | wc -l"
echo "  ipvsadm:  docker exec k8s-internals-worker ipvsadm -L -n | wc -l"
