# EDC-CE Deployment: Consumer Instance

This guide provides instructions and files required to deploy the **consumer instance** of the [Sovity Dataspace Connector Community Edition (EDC-CE)](https://github.com/sovity/edc-ce).

📍 An example consumer instance is hosted here: https://edc-consumer.data-container.net

## 📦 Included Resources

| File               | Purpose                        |
|--------------------|--------------------------------|
| [`namespace.yaml`](namespace.yaml) | Creates a dedicated namespace `edc-consumer` |
| [`consumer-secrets.yaml`](consumer-secrets.yaml) | Contains API auth key and database password |
| [`configmap.yaml`](configmap.yaml) | Configuration for environment variables |
| [`deployment.yaml`](deployment.yaml) | Deployment of the EDC Connector |
| [`service.yaml`](service.yaml) | Internal Kubernetes service     |
| [`ingress.yaml`](ingress.yaml) | Ingress configuration with TLS  |
| [`certificate.yaml`](certificate.yaml) | Let's Encrypt certificate for edc-consumer.data-container.net |
| [`deployment-ui.yaml`](deployment-ui.yaml) | Deployment of the UI component  |
| [`service-ui.yaml`](service-ui.yaml)  | Service for UI component |
| [`ingress-ui.yaml`](ingress-ui.yaml)  | Ingress configuration for UI component  |


## 🔧 Provider Deployment Instructions

Before you start gather the following information:
* DB information (host, user, password)
* a DID for your consumer (basic [instructions here](did_oyd/create_did.txt))

Perform the following steps to deploy the connector:
1) create namespace `edc-consumer`:
    ```bash
    kubectl apply -f namespace.yaml
    ```
    *Note:* To undo any of the following steps, delete the namespace and start over.
    ```bash
    kubectl delete namespace edc-consumer
    ```

2) create `consumer-secrets.yaml` by supplying your Postgres password and generating a new API key using the following [script](create-secret.sh):
    ```bash
    export POSTGRES_PASSWORD="your-secure-db-password"
    export CONSUMER_API_KEY=$(openssl rand -hex 32)
    if [ -z "$PROVIDER_API_KEY" ]; then
      echo "❌ Error: PROVIDER_API_KEY environment variable is not set."
      exit 1
    fi
    if [ -z "$POSTGRES_PASSWORD" ]; then
      echo "❌ Error: POSTGRES_PASSWORD environment variable is not set."
      exit 1
    fi
    SECRET_FILE="consumer-secrets.yaml"
    cat > "$SECRET_FILE" <<EOF
    apiVersion: v1
    kind: Secret
    metadata:
      name: consumer-secrets
      namespace: edc-consumer
    type: Opaque
    stringData:
      EDC_API_AUTH_KEY: "$CONSUMER_API_KEY"
      POSTGRES_PASSWORD: "$POSTGRES_PASSWORD"
    EOF
    kubectl apply -f "$SECRET_FILE"
    ```

3) set required environment variables in `configmap.yaml`:
  ([list of available options](https://github.com/sovity/edc-ce/blob/main/docs/deployment-guide/config/connector-ce/README.md))
    ```bash
    kubectl apply -f configmap.yaml
    ```

4) apply deployment:
    ```bash
    kubectl apply -f deployment.yaml
    ```
    *Note:* wait for the pod to start and you see in the log something similar to:
    ```
    [INFO] Log4jMonitor - Runtime 0198d758-aa89-75bf-a294-4b0d78893404 ready
    ```

5) apply `service.yaml` / `ingress.yaml` / `certificate.yaml`:
  ```bash  
  kubectl apply -f service.yaml
  kubectl apply -f ingress.yaml
  kubectl apply -f certificate.yaml
  ```

### 🔍 Verifying Provider Deployment

#### ✅ Pod Status

```bash
kubectl get pods -n edc-consumer
kubectl logs -n edc-consumer deployment/edc-consumer
```

Expected output:
```
...
```

#### 🌐 API Access Test
Make sure the `CONSUMER_API_KEY` environment variable is still exported in your shell session.
*Note:* to access the public instance use
`export CONSUMER_API_KEY="5b6e4f5d12ab67c44c711fb96c1da7507d60f4b24dd5569228664aaa5271d024"

```bash
curl -H "X-Api-Key: $CONSUMER_API_KEY" https://edc-consumer.data-container.net/management/wrapper/ui/pages/dashboard-page
```
should show something similar to this (from [sovity documentation](https://edc-ce.docs.sovity.de/backend/what-is-the-management-api/health-check-api)):
```json=
{

}
```

## 🔧 UI Deployment Instructions

Once the connector is successfully running, you can deploy the UI:
1) apply UI deployment:
    ```bash
    kubectl apply -f deployment-ui.yaml
    ```
2) apply `service-ui.yaml` and `ingress-ui.yaml`:
    ```bash  
    kubectl apply -f service-ui.yaml
    kubectl apply -f ingress-ui.yaml
    ```

### 🔍 Verifying UI Deployment

#### ✅ Pod Status

```bash
kubectl get pods -n edc-consumer
kubectl logs -n edc-consumer deployment/consumer-ui
```

should show something similar to:
```
...
```

####  🌍 Open in a Web Browser
URL: https://edc-consumer.data-container.net

#### 🧪 Functional Testing

Follow the [Walkthrough Guide](https://edc-ce.docs.sovity.de/frontend/walkthrough-guide) to test your deployment by publishing assets, accepting contract offers, and tracking data transfers.

[back to overview](/OwnYourData/sovity-edc-k8s-demo/blob/main/README.md)