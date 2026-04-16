# Mongo Express with Ingress and TLS

This project demonstrates how to deploy Mongo Express with secure HTTPS access using Kubernetes Ingress and TLS certificates in a minikube environment.

## Architecture Overview

```
Browser (https://mongo.local)
         ↓
    Ingress (TLS termination)
         ↓
  mongo-express-service
         ↓
   mongo-express pod
         ↓
   mongodb-service
         ↓
     mongodb pod
```

## Prerequisites

- minikube installed and running
- kubectl configured
- OpenSSL installed (for certificate generation)

## Quick Start

Run the automated setup script:

```bash
cd HCHRE-7930/Ingress-TLS
chmod +x setup.sh
./setup.sh
```

Then in a separate terminal, start the minikube tunnel:

```bash
minikube tunnel
```

Access the application at: **https://mongo.local**

## Manual Setup

If you prefer to set up manually, follow these steps:

### 1. Enable Ingress Controller

```bash
minikube addons enable ingress
```

### 2. Deploy MongoDB

```bash
kubectl apply -f mongodb-deployment.yaml
kubectl apply -f mongodb-service.yaml
```

### 3. Deploy Mongo Express

```bash
kubectl apply -f mongo-express-deployment.yaml
kubectl apply -f mongo-express-service.yaml
```

### 4. Generate TLS Certificates

```bash
chmod +x generate-tls-certs.sh
./generate-tls-certs.sh
```

This creates:
- `tls.key` - Private key
- `tls.crt` - Self-signed certificate
- `mongo-express-tls-secret.yaml` - Kubernetes secret manifest

### 5. Create TLS Secret

```bash
kubectl apply -f mongo-express-tls-secret.yaml
```

Or create directly:

```bash
kubectl create secret tls mongo-express-tls --cert=tls.crt --key=tls.key
```

### 6. Deploy Ingress

```bash
kubectl apply -f mongo-express-ingress.yaml
```

### 7. Configure /etc/hosts

Get minikube IP:

```bash
minikube ip
```

Add to `/etc/hosts` (replace `<MINIKUBE_IP>` with actual IP):

```bash
echo "<MINIKUBE_IP> mongo.local" | sudo tee -a /etc/hosts
```

### 8. Start Minikube Tunnel

In a separate terminal (keep it running):

```bash
minikube tunnel
```

This requires sudo privileges and must remain active.

### 9. Access the Application

Open your browser and navigate to:

```
https://mongo.local
```

**Login Credentials:**
- Username: `admin`
- Password: `pass`

**Note:** You'll see a security warning because we're using a self-signed certificate. This is expected for local development. Click "Advanced" and proceed to the site.

## Files Description

| File | Description |
|------|-------------|
| `mongodb-deployment.yaml` | MongoDB database deployment |
| `mongodb-service.yaml` | MongoDB ClusterIP service |
| `mongo-express-deployment.yaml` | Mongo Express web UI deployment |
| `mongo-express-service.yaml` | Mongo Express ClusterIP service |
| `mongo-express-ingress.yaml` | Ingress resource with TLS configuration |
| `generate-tls-certs.sh` | Script to generate self-signed TLS certificates |
| `setup.sh` | Automated setup script |

## Ingress Configuration Details

The Ingress resource includes:

- **TLS Configuration**: Uses `mongo-express-tls` secret for HTTPS
- **Host**: `mongo.local`
- **Path Rewriting**: Configured with `nginx.ingress.kubernetes.io/rewrite-target: /`
- **SSL Redirect**: Forces HTTPS with `nginx.ingress.kubernetes.io/ssl-redirect: "true"`
- **Backend Service**: Routes to `mongo-express-service` on port 8081

## Verification Commands

Check deployment status:

```bash
kubectl get deployments
kubectl get services
kubectl get ingress
kubectl get secrets
```

View Mongo Express logs:

```bash
kubectl logs -f deployment/mongo-express
```

View MongoDB logs:

```bash
kubectl logs -f deployment/mongodb
```

Check Ingress details:

```bash
kubectl describe ingress mongo-express-ingress
```

## Troubleshooting

### Ingress not working

1. Verify Ingress controller is running:
   ```bash
   kubectl get pods -n ingress-nginx
   ```

2. Check Ingress status:
   ```bash
   kubectl describe ingress mongo-express-ingress
   ```

3. Ensure minikube tunnel is running

### Cannot access mongo.local

1. Verify /etc/hosts entry:
   ```bash
   cat /etc/hosts | grep mongo.local
   ```

2. Check minikube IP:
   ```bash
   minikube ip
   ```

3. Ensure they match

### TLS certificate errors

The self-signed certificate will show a warning in browsers. This is expected. To avoid warnings in production, use a certificate from a trusted CA.

### Pods not starting

Check pod status:
```bash
kubectl get pods
kubectl describe pod <pod-name>
kubectl logs <pod-name>
```

## Cleanup

Remove all resources:

```bash
kubectl delete -f .
```

Remove /etc/hosts entry:

```bash
sudo sed -i.bak '/mongo.local/d' /etc/hosts
```

Stop minikube tunnel (Ctrl+C in the tunnel terminal)

## Security Notes

- This setup uses self-signed certificates suitable for local development only
- Default credentials are used for demonstration purposes
- For production:
  - Use certificates from a trusted CA (Let's Encrypt, etc.)
  - Store credentials in Kubernetes Secrets
  - Enable authentication and authorization
  - Use network policies to restrict access
  - Enable TLS for MongoDB connections

## Additional Resources

- [Kubernetes Ingress Documentation](https://kubernetes.io/docs/concepts/services-networking/ingress/)
- [NGINX Ingress Controller](https://kubernetes.github.io/ingress-nginx/)
- [Minikube Documentation](https://minikube.sigs.k8s.io/docs/)
- [Mongo Express GitHub](https://github.com/mongo-express/mongo-express)

## License

This is a demonstration project for educational purposes.