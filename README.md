# Parca on Kubernetes with Colima

This repository contains everything you need to run Parca (continuous profiling) on a local Kubernetes cluster using Colima.

## 📁 Files

- **TUTORIAL.md** - Complete step-by-step tutorial with explanations
- **parca-server.yaml** - Kubernetes manifest for Parca Server deployment
- **quickstart.sh** - Automated setup script
- **README.md** - This file

## 🚀 Quick Start

### Option 1: Automated Setup (Recommended)

Run the quickstart script:

```bash
chmod +x quickstart.sh
./quickstart.sh
```

### Option 2: Manual Setup

Follow the detailed tutorial:

```bash
# 1. Start Colima with Kubernetes
colima start --kubernetes --cpu 4 --memory 8

# 2. Create namespace
kubectl create namespace parca

# 3. Deploy Parca Agent
kubectl apply -f https://github.com/parca-dev/parca-agent/releases/download/v0.43.0/kubernetes-manifest.yaml

# 4. Deploy Parca Server
kubectl apply -f parca-server.yaml

# 5. Wait for pods to be ready
kubectl get pods -n parca -w

# 6. Access the UI
kubectl -n parca port-forward service/parca 7070:7070
```

Then open http://localhost:7070 in your browser.

## 🔍 What is Parca?

Parca is a continuous profiling tool that helps you:
- **Understand performance** - See where your application spends CPU and memory
- **Optimize resource usage** - Identify inefficient code paths
- **Debug production issues** - Profile live applications without overhead
- **Track performance over time** - Historical profiling data

## 📊 Architecture

```
┌─────────────────┐
│  Parca Server   │ ← Web UI & Storage (Port 7070)
│   (Deployment)  │
└────────┬────────┘
         │ Scrapes profiles
         ▼
┌─────────────────┐
│  Parca Agent    │ ← Collects profiles (Port 7071)
│  (DaemonSet)    │    Runs on each node
└─────────────────┘
         │
         ▼
   Your Application
```

## 🛠️ Components

### Parca Agent (DaemonSet)
- Runs on every Kubernetes node
- Collects CPU, memory, and goroutine profiles
- Uses eBPF for low-overhead profiling
- Exposes metrics on port 7071

### Parca Server (Deployment)
- Web UI for viewing profiles
- Storage backend for historical data
- Scrapes data from Parca Agent
- Exposes UI on port 7070

## 📝 Common Issues & Solutions

### Issue: Connection Refused on Port Forward

**Problem:**
```
error forwarding port 7071 to pod: Connection refused
```

**Solution:**
You're trying to port-forward to the agent pod directly. Instead, deploy the Parca Server and port-forward to the service:

```bash
kubectl apply -f parca-server.yaml
kubectl -n parca port-forward service/parca 7070:7070
```

### Issue: Pod Stuck in ContainerCreating

**Check:**
```bash
kubectl describe pod -n parca <pod-name>
```

**Common causes:**
- Image pull in progress (wait a few minutes)
- Insufficient resources (increase Colima CPU/memory)
- Storage issues (check PVC status)

### Issue: Parca Server Shows No Data

**Solution:**
1. Check if Parca Agent is running:
   ```bash
   kubectl get pods -n parca
   ```

2. Verify agent logs:
   ```bash
   kubectl logs -n parca -l app.kubernetes.io/name=parca-agent
   ```

3. Check if scrape configuration is correct in `parca-server.yaml`

## 🧹 Cleanup

```bash
# Delete all Parca resources
kubectl delete namespace parca

# Stop Colima
colima stop

# Completely remove Colima VM
colima delete
```

## 📚 Resources

- [Parca Documentation](https://www.parca.dev/docs/)
- [Parca GitHub](https://github.com/parca-dev/parca)
- [Colima GitHub](https://github.com/abiosoft/colima)
- [Kubernetes Documentation](https://kubernetes.io/docs/)

## 🤝 Contributing

Feel free to improve this tutorial by:
- Adding more examples
- Fixing issues
- Improving documentation
- Adding advanced configurations

## 📄 License

This tutorial is provided as-is for educational purposes.
