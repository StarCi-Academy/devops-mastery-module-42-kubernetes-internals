# Lesson 1 — Node Runtime: kubelet, kube-proxy, CRI

## Overview

Hands-on lab for **DevOps Mastery Module 42 — Kubernetes Internals**, lesson 1.

Topics covered: kubelet pod lifecycle, kube-proxy iptables/IPVS modes, CRI gRPC interface, debug via `crictl`.

## Prerequisites

- Docker Desktop / Docker Engine
- `kind` 0.20+
- `kubectl` 1.28+
- WSL2 Ubuntu 22.04+ on Windows

## Repo structure

```
1-node-runtime-kubelet-kube-proxy-cri/
├── kind-3node.yaml                        # kind cluster config (3 nodes: 1 control-plane + 2 workers)
├── manifests/
│   ├── web-deployment.yaml               # 3-replica nginx Deployment with liveness+readiness probes
│   └── web-service.yaml                  # ClusterIP Service for kube-proxy rule demo
└── scripts/
    ├── trace-pod-lifecycle.sh            # tail kubelet log, filter 4 lifecycle phases + 2 failure keywords
    ├── deploy-1000-services.sh           # spawn N dummy Services to demonstrate iptables vs IPVS scale
    └── simulate-stuck-pod.sh             # deploy Pod with bad image to simulate ErrImagePull stuck state
```

## Quick start

```bash
# Create cluster (or reuse from lesson 0)
kind create cluster --name k8s-internals --config kind-3node.yaml

# Deploy demo workload
kubectl apply -f manifests/web-deployment.yaml
kubectl apply -f manifests/web-service.yaml
kubectl get pod,svc,endpoints -l app=web

# Cleanup
kind delete cluster --name k8s-internals
```

## Lab flows (summary)

| Flow | What you observe |
|------|-----------------|
| 1 | kubelet log — PullImage / RunPodSandbox / StartContainer / prober |
| 2 | iptables NAT probability chain for Service ClusterIP |
| 3 | iptables vs IPVS rule count at 1000 Services scale |
| 4 | CRI socket via `crictl ps` / `crictl inspect` |
| 5 | ErrImagePull stuck pod — simulate ContainerCreating failure |
