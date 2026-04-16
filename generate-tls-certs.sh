#!/bin/bash

# Script to generate self-signed TLS certificates for mongo.local

echo "Generating TLS certificates for mongo.local..."

# Generate private key
openssl genrsa -out tls.key 2048

# Generate certificate signing request
openssl req -new -key tls.key -out tls.csr -subj "/CN=mongo.local/O=MongoExpress"

# Generate self-signed certificate (valid for 365 days)
openssl x509 -req -days 365 -in tls.csr -signkey tls.key -out tls.crt

echo "TLS certificates generated successfully!"
echo "Files created: tls.key, tls.crt, tls.csr"

# Create Kubernetes secret
echo ""
echo "Creating Kubernetes secret 'mongo-express-tls'..."
kubectl create secret tls mongo-express-tls \
  --cert=tls.crt \
  --key=tls.key \
  --dry-run=client -o yaml > mongo-express-tls-secret.yaml

echo "Secret manifest created: mongo-express-tls-secret.yaml"
echo ""
echo "To apply the secret, run:"
echo "kubectl apply -f mongo-express-tls-secret.yaml"

# Clean up CSR file
rm tls.csr

echo ""
echo "Done! Certificate files (tls.key, tls.crt) are ready."