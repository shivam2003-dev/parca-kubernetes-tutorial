#!/bin/bash

set -e

echo "🚀 Parca on Kubernetes with Colima - Quick Start"
echo "================================================"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check if colima is installed
if ! command -v colima &> /dev/null; then
    echo -e "${RED}❌ Colima is not installed${NC}"
    echo "Install it with: brew install colima"
    exit 1
fi

# Check if kubectl is installed
if ! command -v kubectl &> /dev/null; then
    echo -e "${RED}❌ kubectl is not installed${NC}"
    echo "Install it with: brew install kubectl"
    exit 1
fi

# Start Colima with Kubernetes
echo -e "\n${YELLOW}Step 1: Starting Colima with Kubernetes...${NC}"
if colima status &> /dev/null; then
    echo -e "${GREEN}✓ Colima is already running${NC}"
else
    echo "This may take several minutes..."
    colima start --kubernetes --cpu 4 --memory 8
    echo -e "${GREEN}✓ Colima started successfully${NC}"
fi

# Verify cluster
echo -e "\n${YELLOW}Step 2: Verifying Kubernetes cluster...${NC}"
kubectl cluster-info
echo -e "${GREEN}✓ Cluster is ready${NC}"

# Create namespace
echo -e "\n${YELLOW}Step 3: Creating parca namespace...${NC}"
if kubectl get namespace parca &> /dev/null; then
    echo -e "${GREEN}✓ Namespace 'parca' already exists${NC}"
else
    kubectl create namespace parca
    echo -e "${GREEN}✓ Namespace created${NC}"
fi

# Deploy Parca Agent
echo -e "\n${YELLOW}Step 4: Deploying Parca Agent...${NC}"
kubectl apply -f https://github.com/parca-dev/parca-agent/releases/download/v0.43.0/kubernetes-manifest.yaml
echo -e "${GREEN}✓ Parca Agent deployed${NC}"

# Wait for agent to be ready
echo -e "\n${YELLOW}Step 5: Waiting for Parca Agent to be ready...${NC}"
kubectl wait --for=condition=ready pod -l app.kubernetes.io/name=parca-agent -n parca --timeout=120s
echo -e "${GREEN}✓ Parca Agent is ready${NC}"

# Deploy Parca Server
echo -e "\n${YELLOW}Step 6: Deploying Parca Server...${NC}"
if [ -f "parca-server.yaml" ]; then
    kubectl apply -f parca-server.yaml
    echo -e "${GREEN}✓ Parca Server deployed${NC}"
else
    echo -e "${RED}❌ parca-server.yaml not found${NC}"
    echo "Please ensure parca-server.yaml is in the current directory"
    exit 1
fi

# Wait for server to be ready
echo -e "\n${YELLOW}Step 7: Waiting for Parca Server to be ready...${NC}"
kubectl wait --for=condition=ready pod -l app.kubernetes.io/name=parca -n parca --timeout=180s
echo -e "${GREEN}✓ Parca Server is ready${NC}"

# Show pod status
echo -e "\n${YELLOW}Current pod status:${NC}"
kubectl get pods -n parca

# Show service status
echo -e "\n${YELLOW}Current service status:${NC}"
kubectl get svc -n parca

echo -e "\n${GREEN}🎉 Setup complete!${NC}"
echo -e "\n${YELLOW}To access Parca UI:${NC}"
echo "  kubectl -n parca port-forward service/parca 7070:7070"
echo ""
echo "  Then open: http://localhost:7070"
echo ""
echo -e "${YELLOW}To view logs:${NC}"
echo "  kubectl logs -n parca -l app.kubernetes.io/name=parca"
echo "  kubectl logs -n parca -l app.kubernetes.io/name=parca-agent"
echo ""
echo -e "${YELLOW}To cleanup:${NC}"
echo "  kubectl delete namespace parca"
echo "  colima stop"
