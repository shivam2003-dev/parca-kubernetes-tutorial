# Parca on Kubernetes with Colima Tutorial

## Overview
This tutorial will guide you through setting up Parca (a continuous profiling tool) on a local Kubernetes cluster using Colima.

## Prerequisites
- macOS system
- Colima installed (`brew install colima`)
- kubectl installed (`brew install kubectl`)
- Docker installed

## Step 1: Start Colima with Kubernetes

Start Colima with Kubernetes support enabled:

```bash
colima start --kubernetes
```

This will:
- Start a VM with Docker runtime
- Install K3s (lightweight Kubernetes)
- Download necessary images
- Configure kubectl context to use Colima

**Expected Output:**
```
INFO[0001] starting colima
INFO[0001] runtime: docker+k3s
INFO[0002] creating and starting ...     context=vm
INFO[0138] provisioning ...              context=docker
INFO[0140] provisioning ...              context=kubernetes
INFO[0373] Switched to context "colima". context=kubernetes
INFO[0374] done
```

Verify your cluster is running:
```bash
kubectl cluster-info
kubectl get nodes
```

## Step 2: Create Parca Namespace

Create a dedicated namespace for Parca:

```bash
kubectl create namespace parca
```

## Step 3: Deploy Parca Agent

The Parca Agent collects profiling data from your applications. Apply the official manifest:

```bash
kubectl apply -f https://github.com/parca-dev/parca-agent/releases/download/v0.43.0/kubernetes-manifest.yaml
```

**Note:** You can ignore the warning about the missing annotation - it's safe.

Verify the agent is running:
```bash
kubectl get pods -n parca
```

Wait until the status shows `Running`:
```bash
watch kubectl get pods -n parca
```

## Step 4: Deploy Parca Server

The Parca Agent alone doesn't provide a UI. You need to deploy the Parca Server to view and analyze profiles.

Apply the Parca Server manifest (see `parca-server.yaml`):

```bash
kubectl apply -f parca-server.yaml
```

## Step 5: Access Parca UI

Once the Parca Server is running, you can access it via port-forwarding:

```bash
kubectl -n parca port-forward service/parca 7070:7070
```

Then open your browser at: `http://localhost:7070`

## Troubleshooting

### Issue: Port-forward connection refused

**Symptom:**
```
error forwarding port 7071 to pod: Connection refused
```

**Cause:** You're trying to port-forward to the parca-agent pod, but the agent doesn't expose a UI on port 7071. You need to deploy the Parca Server.

**Solution:** Deploy the Parca Server (Step 4) and port-forward to the service instead of the pod.

### Verify Pod Status

```bash
# Check if pods are running
kubectl get pods -n parca

# Check pod logs
kubectl logs -n parca <pod-name>

# Describe pod for more details
kubectl describe pod -n parca <pod-name>
```

### Check Service Endpoints

```bash
# List all services in parca namespace
kubectl get svc -n parca

# Check service details
kubectl describe svc -n parca parca
```

## Useful Commands

```bash
# Set parca as default namespace (optional)
kubectl config set-context --current --namespace=parca

# Alias for quick access (add to ~/.zshrc)
alias kgp='kubectl get pods'
alias kgs='kubectl get svc'
alias kd='kubectl describe'
alias kl='kubectl logs'

# Delete all Parca resources
kubectl delete namespace parca

# Stop Colima
colima stop

# Delete Colima VM
colima delete
```

## Next Steps

1. Configure your applications to be profiled by Parca
2. Explore the Parca UI to view CPU profiles, memory allocations, etc.
3. Set up persistent storage for profile data
4. Configure RBAC for production environments

## Resources

- [Parca Documentation](https://www.parca.dev/docs/)
- [Parca Agent GitHub](https://github.com/parca-dev/parca-agent)
- [Parca Server GitHub](https://github.com/parca-dev/parca)
- [Colima Documentation](https://github.com/abiosoft/colima)
