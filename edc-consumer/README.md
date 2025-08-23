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


## 🔧 Consumer Deployment Instructions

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
    *Note:* wait for the pod to start and you see in the logs (`kubectl logs -n edc-consumer deployment/edc-consumer`) something similar to:
    ```
    [INFO] Log4jMonitor - Runtime 0198d7d9-ca2c-7c2f-8ea3-1a6fa040376e ready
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
$ kubectl get pods -n edc-consumer
NAME                            READY   STATUS    RESTARTS   AGE
edc-consumer-658f486c75-7wbqw   1/1     Running   0          2m56s

$ kubectl logs -n edc-consumer deployment/edc-consumer
2025-08-23 16:53:51,170 [WARN] Log4jMonitor - Warnings occurred during configuration evaluation:
    - WARN web.http.control.path: Property set to 'warn if overriden' value=/control. Documentation: API Group 'Control' contains API endpoints for control plane/data plane interaction and should be non-public, this is the base path.
    - WARN web.http.control.port: Property set to 'warn if overriden' value=8183. Documentation: API Group 'Control' contains API endpoints for control plane/data plane interaction and should be non-public, this is the port.
    - WARN web.http.management.path: Property set to 'warn if overriden' value=/management. Documentation: API Group 'Management' contains API endpoints for EDC interaction and should be protected from unauthorized access. This is the base path.
    - WARN web.http.management.port: Property set to 'warn if overriden' value=8182. Documentation: API Group 'Management' contains API endpoints for EDC interaction and should be protected from unauthorized access. This is the port.
    - WARN web.http.public.path: Property set to 'warn if overriden' value=/api/public. Documentation: API Group 'Public' contains public data plane API endpoints. This is the base path.
    - WARN web.http.public.port: Property set to 'warn if overriden' value=8184. Documentation: API Group 'Public' contains public data plane API endpoints. This is the port.
2025-08-23 16:53:52,190 [WARN] Log4jMonitor - Config group web.http.default has been deprecated, please configure the default api context under web.http
SLF4J(W): No SLF4J providers were found.
SLF4J(W): Defaulting to no-operation (NOP) logger implementation
SLF4J(W): See https://www.slf4j.org/codes.html#noProviders for further details.
2025-08-23 16:53:54,442 [WARN] Log4jMonitor - No TokenDecorator was registered. The 'scope' field of outgoing protocol messages will be empty
2025-08-23 16:53:55,602 [INFO] FlywayExecutor - Database: jdbc:postgresql://postgres.default.svc.cluster.local:5432/edc_consumer (PostgreSQL 15.5)
2025-08-23 16:53:55,805 [INFO] DbValidate - Successfully validated 3 migrations (execution time 00:00.094s)
2025-08-23 16:53:55,971 [INFO] DbMigrate - Current version of schema "public": 14.0.0
2025-08-23 16:53:55,982 [INFO] DbMigrate - Schema "public" is up to date. No migration necessary.
2025-08-23 16:53:56,909 [INFO] Log4jMonitor - S3: edc.aws.access.key and edc.aws.secret.access.key were not found in the vault, DefaultCredentialsProvider will be used
2025-08-23 16:54:02,462 [WARN] Log4jMonitor - Regenerated keys: private key alias = transfer-proxy-private, certificate alias = transfer-proxy-public
2025-08-23 16:54:03,168 [INFO] Log4jMonitor - Data Plane Instance 'https://edc-consumer.data-container.net/api/public' is already correctly registered.
2025-08-23 16:54:03,204 [INFO] Log4jMonitor - 114 service extensions started
2025-08-23 16:54:03,213 [INFO] Log4jMonitor - Runtime 0198d7d9-ca2c-7c2f-8ea3-1a6fa040376e ready
```

#### 🌐 API Access Test
Make sure the `CONSUMER_API_KEY` environment variable is still exported in your shell session.
*Note:* to access the public instance use
`export CONSUMER_API_KEY="5b6e4f5d12ab67c44c711fb96c1da7507d60f4b24dd5569228664aaa5271d024"`

```bash
curl -H "X-Api-Key: $CONSUMER_API_KEY" https://edc-consumer.data-container.net/management/wrapper/ui/pages/dashboard-page
```
should show something similar to this (from [sovity documentation](https://edc-ce.docs.sovity.de/backend/what-is-the-management-api/health-check-api)):
```json=
{
  "numAssets": 0,
  "numPolicies": 1,
  "numContractDefinitions": 0,
  "numContractAgreementsConsuming": 0,
  "numContractAgreementsProviding": 0,
  "transferProcessesConsuming": {
    "numTotal": 0,
    "numRunning": 0,
    "numOk": 0,
    "numError": 0
  },
  "transferProcessesProviding": {
    "numTotal": 0,
    "numRunning": 0,
    "numOk": 0,
    "numError": 0
  },
  "managementApiUrlShownInDashboard": "https://edc-consumer.data-container.net/management",
  "connectorEndpoint": "https://edc-consumer.data-container.net/api/dsp",
  "connectorParticipantId": "did:web:oydid.ownyourdata.eu:zQmcEcBqkCNqp8JjDw3koQXcXhRySRUC9VqgQehvsu8yatA",
  "connectorTitle": "Example Connector",
  "connectorDescription": "Example Connector Description",
  "connectorCuratorUrl": "https://example.com",
  "connectorCuratorName": "Example Company",
  "connectorMaintainerUrl": "https://sovity.de",
  "connectorMaintainerName": "sovity GmbH"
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
$ kubectl get pods -n edc-consumer
NAME                            READY   STATUS    RESTARTS   AGE
consumer-ui-cfb74666f-dv4vw     1/1     Running   0          20s
edc-consumer-658f486c75-7wbqw   1/1     Running   0          4m53s

$ kubectl logs -n edc-consumer deployment/consumer-ui
  ▲ Next.js 14.2.27
  - Local:        http://localhost:8080
  - Network:      http://0.0.0.0:8080

 ✓ Starting...
 ✓ Ready in 487ms
```

####  🌍 Open in a Web Browser
URL: https://edc-consumer.data-container.net

#### 🧪 Functional Testing

Follow the [Walkthrough Guide](https://edc-ce.docs.sovity.de/frontend/walkthrough-guide) to test your deployment by publishing assets, accepting contract offers, and tracking data transfers.

[back to overview](/OwnYourData/sovity-edc-k8s-demo/blob/main/README.md)