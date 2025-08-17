# EDC-CE Deployment: Consumer Instance

This folder contains instructions and files required to deploy the **consumer instance** of the Sovity Dataspace Connector Community Edition (EDC-CE).

📍 An example consumer instance is hosted here: [https://edc-consumer.data-container.net](https://edc-consumer.data-container.net)

---

## 📦 Included Resources

| File               | Purpose                        |
|--------------------|--------------------------------|
| `namespace.yaml`   | Creates a dedicated namespace `edc-consumer` |
| `secrets.yaml`     | Contains API auth key and database password |
| `configmap.yaml`   | Configuration for environment variables |
| `deployment.yaml`  | Deployment of the EDC Connector |
| `service.yaml`     | Internal Kubernetes service     |
| `ingress.yaml`     | Ingress configuration with TLS |

---

## 🔧 Deployment Instructions

Apply the manifests in the following order:

```bash
kubectl apply -f namespace.yaml
kubectl apply -f secrets.yaml
kubectl apply -f configmap.yaml
kubectl apply -f deployment.yaml
kubectl apply -f service.yaml
kubectl apply -f ingress.yaml
```
