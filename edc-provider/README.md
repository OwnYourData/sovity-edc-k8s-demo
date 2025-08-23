# EDC-CE Deployment: Provider Instance

This guide provides instructions and files required to deploy the **provider instance** of the [Sovity Dataspace Connector Community Edition (EDC-CE)](https://github.com/sovity/edc-ce).

📍 An example provider instance is hosted here: https://edc-provider.ownyourdata.eu

## 📦 Included Resources

| File               | Purpose                        |
|--------------------|--------------------------------|
| [`namespace.yaml`](namespace.yaml) | Creates a dedicated namespace `edc-provider` |
| [`provider-secrets.yaml`](provider-secrets.yaml) | Contains API auth key and database password |
| [`configmap.yaml`](configmap.yaml) | Configuration for environment variables |
| [`deployment.yaml`](deployment.yaml) | Deployment of the EDC Connector |
| [`service.yaml`](service.yaml) | Internal Kubernetes service     |
| [`ingress.yaml`](ingress.yaml) | Ingress configuration with TLS  |
| [`certificate.yaml`](certificate.yaml) | Let's Encrypt certificate for edc-provider.ownyourdata.eu |
| [`deployment-ui.yaml`](deployment-ui.yaml) | Deployment of the UI component  |
| [`service-ui.yaml`](service-ui.yaml)  | Service for UI component |
| [`ingress-ui.yaml`](ingress-ui.yaml)  | Ingress configuration for UI component  |


## 🔧 Connector Deployment Instructions

Before you start, gather the following information:
* DB information (host, user, password)
* a DID for your provider (basic [instructions here](did_oyd/create_did.txt))

Perform the following steps to deploy the connector:
1) create namespace `edc-provider`:
    ```bash
    kubectl apply -f namespace.yaml
    ```
    *Note:* To undo any of the following steps, delete the namespace and start over.
    ```bash
    kubectl delete namespace edc-provider
    ```

2) create `provider-secrets.yaml` by supplying your Postgres password and generating a new API key using the following [script](create-secret.sh):
    ```bash
    export POSTGRES_PASSWORD="your-secure-db-password"
    export PROVIDER_API_KEY=$(openssl rand -hex 32)
    if [ -z "$PROVIDER_API_KEY" ]; then
      echo "❌ Error: PROVIDER_API_KEY environment variable is not set."
      exit 1
    fi
    if [ -z "$POSTGRES_PASSWORD" ]; then
      echo "❌ Error: POSTGRES_PASSWORD environment variable is not set."
      exit 1
    fi
    SECRET_FILE="provider-secrets.yaml"
    cat > "$SECRET_FILE" <<EOF
    apiVersion: v1
    kind: Secret
    metadata:
      name: provider-secrets
      namespace: edc-provider
    type: Opaque
    stringData:
      EDC_API_AUTH_KEY: "$PROVIDER_API_KEY"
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
    *Note:* wait for the pod to start and you see in the logs (`kubectl logs -n edc-provider deployment/edc-provider`) something similar to:
    ```
    [INFO] Log4jMonitor - Runtime 0198d758-aa89-75bf-a294-4b0d78893404 ready
    ```

5) apply `service.yaml` / `ingress.yaml` / `certificate.yaml`:
    ```bash  
    kubectl apply -f service.yaml
    kubectl apply -f ingress.yaml
    kubectl apply -f certificate.yaml
    ```

### 🔍 Verifying Connector Deployment

#### ✅ Pod Status

```bash
kubectl get pods -n edc-provider
kubectl logs -n edc-provider deployment/edc-provider
```

Expected output:
```
$ kubectl get pods -n edc-provider
NAME                           READY   STATUS    RESTARTS   AGE
edc-provider-cb8d9bd55-2d86q   1/1     Running   0          23h

$ kubectl logs -n edc-provider deployment/edc-provider
2025-08-16 14:29:06,736 [WARN] Log4jMonitor - Config group web.http.default has been deprecated, please configure the default api context under web.http
SLF4J(W): No SLF4J providers were found.
SLF4J(W): Defaulting to no-operation (NOP) logger implementation
SLF4J(W): See https://www.slf4j.org/codes.html#noProviders for further details.
2025-08-16 14:29:07,764 [WARN] Log4jMonitor - No TokenDecorator was registered. The 'scope' field of outgoing protocol messages will be empty
2025-08-16 14:29:08,252 [INFO] FlywayExecutor - Database: jdbc:postgresql://db-cluster-postgresql.default.svc.cluster.local:5432/edc_provider (PostgreSQL 11.7)
2025-08-16 14:29:08,399 [INFO] DbValidate - Successfully validated 3 migrations (execution time 00:00.087s)
2025-08-16 14:29:08,438 [INFO] DbMigrate - Current version of schema "public": 14.0.0
2025-08-16 14:29:08,443 [INFO] DbMigrate - Schema "public" is up to date. No migration necessary.
2025-08-16 14:29:08,832 [INFO] Log4jMonitor - S3: edc.aws.access.key and edc.aws.secret.access.key were not found in the vault, DefaultCredentialsProvider will be used
2025-08-16 14:29:13,336 [WARN] Log4jMonitor - Regenerated keys: private key alias = transfer-proxy-private, certificate alias = transfer-proxy-public
2025-08-16 14:29:13,540 [INFO] Log4jMonitor - Data Plane Instance 'https://edc-provider.ownyourdata.eu/api/public' is already correctly registered.
2025-08-16 14:29:13,542 [INFO] Log4jMonitor - 114 service extensions started
2025-08-16 14:29:13,543 [INFO] Log4jMonitor - Runtime 0198b348-c14a-7302-988c-997cf89e6420 ready
```

#### 🌐 API Access Test
Make sure the `PROVIDER_API_KEY` environment variable is still exported in your shell session.
*Note:* to access the public instance use
`export PROVIDER_API_KEY="5b6e4f5d12ab67c44c711fb96c1da7507d60f4b24dd5569228664aaa5271d024"`

```bash
curl -H "X-Api-Key: $PROVIDER_API_KEY" https://edc-provider.ownyourdata.eu/management/wrapper/ui/pages/dashboard-page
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
  "managementApiUrlShownInDashboard": "https://edc-provider.ownyourdata.eu/management",
  "connectorEndpoint": "https://edc-provider.ownyourdata.eu/api/dsp",
  "connectorParticipantId": "did:web:oydid.ownyourdata.eu:zQmUH1XaDWwsupdRH5jLDGkSoizqECNCibrZzMuqbsRkCQB",
  "connectorTitle": "Example Connector",
  "connectorDescription": "Example Connector Description",
  "connectorCuratorUrl": "https://example.com",
  "connectorCuratorName": "Example Company",
  "connectorMaintainerUrl": "https://sovity.de",
  "connectorMaintainerName": "sovity GmbH"
}
```

### What can go wrong
#### ❌ Missing Issuer in `edc-provider`
```bash
kubectl get issuer letsencrypt-prod -n default -o yaml | \
  sed 's/namespace: default/namespace: edc-provider/' | \
  kubectl apply -f -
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
kubectl get pods -n edc-provider
kubectl logs -n edc-provider deployment/provider-ui
```

should show something similar to:
```
$ kubectl get pods -n edc-provider
NAME                           READY   STATUS    RESTARTS   AGE
edc-provider-cb8d9bd55-2d86q   1/1     Running   0          23h
provider-ui-68dd75dbbf-sdcxn   1/1     Running   0          23h

$ kubectl logs -n edc-provider deployment/provider-ui
  ▲ Next.js 14.2.27
  - Local:        http://localhost:8080
  - Network:      http://0.0.0.0:8080

 ✓ Starting...
 ✓ Ready in 475ms
```

####  🌍 Open in a Web Browser
URL: https://edc-provider.ownyourdata.eu

#### 🧪 Functional Testing

Follow the [Walkthrough Guide](https://edc-ce.docs.sovity.de/frontend/walkthrough-guide) to test your deployment by publishing assets and tracking data transfers.

[Back to Overview](/OwnYourData/sovity-edc-k8s-demo/blob/main/README.md)