# 2 — CNI & Pod Networking

Hands-on lab for the **CNI & Pod Networking** lesson (DevOps Mastery · Kubernetes Internals).

You spin up a 3-node `kind` cluster with the default CNI **disabled**, install **Calico**, then
observe BGP peering, enforce **NetworkPolicy**, and trace pod-to-service packets across nodes.

## Layout

| File | Role |
|---|---|
| `kind-no-cni.yaml` | kind cluster config with `disableDefaultCNI: true` so Calico replaces kindnet (3 nodes). |
| `manifests/namespaces.yaml` | Namespaces `web` (frontend) and `api` (backend). |
| `manifests/backend.yaml` | `backend` Deployment + Service in namespace `api` (replies `Welcome to backend service`). |
| `manifests/frontend.yaml` | `frontend` Deployment in namespace `web` (curl client). |
| `manifests/netpol-deny-all.yaml` | Lock-down: deny all ingress into namespace `api`. |
| `manifests/netpol-allow-from-web.yaml` | Selective cross-namespace allow (`web/frontend` → `api/backend`), correct **AND** form. |
| `manifests/netpol-allow-from-web-bug.yaml` | Intentionally **WRONG** OR form for Flow 5 (unexpected-allow demo). |

## Quick start

```bash
# 1. Create a kind cluster with NO default CNI
kind create cluster --name k8s-cni --config kind-no-cni.yaml

# 2. Install Calico CNI from the official manifest
kubectl apply -f https://raw.githubusercontent.com/projectcalico/calico/v3.27.0/manifests/calico.yaml

# 3. Wait for Calico to be Ready
kubectl -n kube-system wait --for=condition=Ready pod -l k8s-app=calico-node --timeout=300s

# 4. Deploy the demo app
kubectl apply -f manifests/
```

## Flows

1. Observe Calico BGP peering (`calicoctl node status` via `kubectl exec`).
2. Apply `deny-all` then `allow-from-web`; verify timeout → 200.
3. Trace pod-to-service traffic with `tcpdump` on the `cali*` interface.
4. Verify the `KUBE-SERVICES` NAT chain (ClusterIP → Pod IP DNAT).
5. Failure mode: apply `netpol-allow-from-web-bug.yaml` (AND→OR), observe the unexpected-allow, then re-apply the correct file.

## Cleanup

```bash
kind delete cluster --name k8s-cni
```

> Lab tier **L0** — everything runs locally inside `kind`. No cloud, zero cost.
