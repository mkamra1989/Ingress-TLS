#!/bin/bash

# Complete setup script for Mongo Express with Ingress and TLS

set -e

echo "=========================================="
echo "Mongo Express with Ingress & TLS Setup"
echo "=========================================="
echo ""

# Step 1: Enable Ingress Controller
echo "Step 1: Enabling Ingress Controller in minikube..."
minikube addons enable ingress
echo "✓ Ingress controller enabled"
echo ""

# Step 2: Deploy MongoDB
echo "Step 2: Deploying MongoDB..."
kubectl apply -f mongodb-deployment.yaml
kubectl apply -f mongodb-service.yaml
echo "✓ MongoDB deployed"
echo ""

# Step 3: Deploy Mongo Express
echo "Step 3: Deploying Mongo Express..."
kubectl apply -f mongo-express-deployment.yaml
kubectl apply -f mongo-express-service.yaml
echo "✓ Mongo Express deployed"
echo ""

# Step 4: Generate TLS certificates
echo "Step 4: Generating TLS certificates..."
if [ ! -f "tls.key" ] || [ ! -f "tls.crt" ]; then
    chmod +x generate-tls-certs.sh
    ./generate-tls-certs.sh
else
    echo "TLS certificates already exist. Skipping generation."
fi
echo ""

# Step 5: Create TLS secret
echo "Step 5: Creating TLS secret..."
if [ -f "mongo-express-tls-secret.yaml" ]; then
    kubectl apply -f mongo-express-tls-secret.yaml
    echo "✓ TLS secret created"
else
    kubectl create secret tls mongo-express-tls --cert=tls.crt --key=tls.key
    echo "✓ TLS secret created directly"
fi
echo ""

# Step 6: Deploy Ingress
echo "Step 6: Deploying Ingress resource..."
kubectl apply -f mongo-express-ingress.yaml
echo "✓ Ingress deployed"
echo ""

# Step 7: Wait for deployments
echo "Step 7: Waiting for deployments to be ready..."
kubectl wait --for=condition=available --timeout=120s deployment/mongodb
kubectl wait --for=condition=available --timeout=120s deployment/mongo-express
echo "✓ All deployments ready"
echo ""

# Step 8: Configure /etc/hosts
echo "Step 8: Configuring /etc/hosts..."
MINIKUBE_IP=$(minikube ip)
echo "Minikube IP: $MINIKUBE_IP"

if grep -q "mongo.local" /etc/hosts; then
    echo "mongo.local already exists in /etc/hosts"
    echo "Current entry:"
    grep "mongo.local" /etc/hosts
    echo ""
    read -p "Do you want to update it? (y/n): " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        sudo sed -i.bak "/mongo.local/d" /etc/hosts
        echo "$MINIKUBE_IP mongo.local" | sudo tee -a /etc/hosts
        echo "✓ /etc/hosts updated"
    fi
else
    echo "$MINIKUBE_IP mongo.local" | sudo tee -a /etc/hosts
    echo "✓ mongo.local added to /etc/hosts"
fi
echo ""

# Step 9: Start minikube tunnel
echo "Step 9: Starting minikube tunnel..."
echo "NOTE: minikube tunnel requires sudo privileges and must run continuously."
echo "It will be started in the background."
echo ""
echo "To start the tunnel manually, run in a separate terminal:"
echo "  minikube tunnel"
echo ""

# Step 10: Display status
echo "=========================================="
echo "Setup Complete!"
echo "=========================================="
echo ""
echo "Resources deployed:"
kubectl get deployments
echo ""
kubectl get services
echo ""
kubectl get ingress
echo ""
echo "To access Mongo Express securely:"
echo "1. Start minikube tunnel (in a separate terminal):"
echo "   minikube tunnel"
echo ""
echo "2. Access the application at:"
echo "   https://mongo.local"
echo ""
echo "3. Login credentials:"
echo "   Username: admin"
echo "   Password: pass"
echo ""
echo "Note: You may see a security warning because we're using"
echo "a self-signed certificate. This is expected for local development."
echo ""
echo "To view logs:"
echo "  kubectl logs -f deployment/mongo-express"
echo ""
echo "To clean up:"
echo "  kubectl delete -f ."
echo "  sudo sed -i.bak '/mongo.local/d' /etc/hosts"
echo "=========================================="