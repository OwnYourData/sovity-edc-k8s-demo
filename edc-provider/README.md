# EDC-CE Deployment: Provider Instance

This folder contains instructions and files required to deploy the **provider instance** of the [Sovity Dataspace Connector Community Edition (EDC-CE)](https://github.com/sovity/edc-ce).

📍 An example provider instance is hosted here: https://edc-provider.ownyourdata.eu

## 📦 Included Resources

| File               | Purpose                        |
|--------------------|--------------------------------|
| [`namespace.yaml`](edc-provider/namespace.yaml) | Creates a dedicated namespace `edc-provider` |
| [`provider-secrets.yaml`](edc-provider/provider-secrets.yaml) | Contains API auth key and database password |
| `configmap.yaml`   | Configuration for environment variables |
| `deployment.yaml`  | Deployment of the EDC Connector |
| `service.yaml`     | Internal Kubernetes service     |
| `ingress.yaml`     | Ingress configuration with TLS  |
| `certificate.yaml` | Lets Encrypt certificate for edc-provider.ownyourdata.eu |
| `deployment-ui.yaml` | Deployment of the UI component  |
| `service-ui.yaml`  | Service for UI component |
| `ingress-ui.yaml`  | Ingress configuration for UI component  |



## 🔧 Deployment Instructions

Before you start gather the following information:
* DB information (host, user, password)
* a DID for your provider

Perform the following steps:
* create namespace `edc-provider`:
  ```bash
  kubectl apply -f namespace.yaml
  ```
* create `provider-secrets.yaml` by providing your Postgres password and a newly generated API key:
  ```bash
  export POSTGRES_PASSWORD="your-secure-db-password"
  export PROVIDER_API_KEY=$(openssl rand -hex 32)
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
* set required environment variables in `configmap.yaml`:
  ([list of available options](https://github.com/sovity/edc-ce/blob/main/docs/deployment-guide/config/connector-ce/README.md))
  ```bash
  kubectl apply -f configmap.yaml
  ```
* apply deployment:
  ```bash
  kubectl apply -f deployment.yaml
  ```
  verify that it works:
  ```bash
  kubectl logs deployment/edc-provider -n edc-provider
  ```
  should not show any errors and is similar to
  ```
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
* apply `service.yaml` / `ingress.yaml` / `certificate.yaml`:
  ```bash  
  kubectl apply -f service.yaml
  kubectl apply -f ingress.yaml
  kubectl apply -f certificate.yaml
  ```

### What can go wrong
#### Missing Issuer in namespace `edc-provider`
```bash
kubectl get issuer letsencrypt-prod -n default -o yaml | \
  sed 's/namespace: default/namespace: edc-provider/' | \
  kubectl apply -f -
```

## 🔍 Verifying Deployment

### ✅ Pod Status

```bash
kubectl get pods -n edc-provider
kubectl logs -n edc-provider deployment/edc-provider
```

### 🌐 API Access Test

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
``

---

## 🧪 Functional Testing

Use the [Walkthrough Guide](https://edc-ce.docs.sovity.de/frontend/walkthrough-guide) to:

- Publish assets
- Accept contract offers
- Track data transfer

[back to overview](/OwnYourData/sovity-edc-k8s-demo/blob/main/README.md)