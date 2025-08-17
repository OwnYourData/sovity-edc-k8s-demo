# EDC-CE Deployment: Consumer Instance

This folder contains instructions and files required to deploy the **consumer instance** of the [Sovity Dataspace Connector Community Edition](https://github.com/sovity/edc-ce) (EDC-CE).

📍 An example consumer instance is hosted here: https://edc-consumer.data-container.net

## 📦 Included Resources

| File               | Purpose                        |
|--------------------|--------------------------------|
| `namespace.yaml`   | Creates a dedicated namespace `edc-consumer` |
| `secrets.yaml`     | Contains API auth key and database password |
| `configmap.yaml`   | Configuration for environment variables |
| `deployment.yaml`  | Deployment of the EDC Connector |
| `service.yaml`     | Internal Kubernetes service     |
| `ingress.yaml`     | Ingress configuration with TLS  |
| `certificate.yaml` | Lets Encrypt certificate        |

## 🔧 Deployment Instructions

Before you start gather the following information:
* DB information (host, user, password)
* a DID for your consumer

Perform the following steps:
* create namespace `edc-consumer`:
  ```bash
  kubectl apply -f namespace.yaml
  ```
* create `consumer-secrets.yaml` by providing your Postgres password and a newly generated API key:
  ```bash
  export POSTGRES_PASSWORD="your-secure-db-password"
  export CONSUMER_API_KEY=$(openssl rand -hex 32)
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
  kubectl logs deployment/edc-consumer -n edc-consumer
  ```
  should not show any errors and is similar to
  ```
  2025-08-17 21:21:23,876 [WARN] Log4jMonitor - Warnings occurred during configuration evaluation:
      - WARN web.http.control.path: Property set to 'warn if overriden' value=/control. Documentation: API Group 'Control' contains API endpoints for control plane/data plane interaction and should be non-public, this is the base path.
      - WARN web.http.control.port: Property set to 'warn if overriden' value=8183. Documentation: API Group 'Control' contains API endpoints for control plane/data plane interaction and should be non-public, this is the port.
      - WARN web.http.management.path: Property set to 'warn if overriden' value=/management. Documentation: API Group 'Management' contains API endpoints for EDC interaction and should be protected from unauthorized access. This is the base path.
      - WARN web.http.management.port: Property set to 'warn if overriden' value=8182. Documentation: API Group 'Management' contains API endpoints for EDC interaction and should be protected from unauthorized access. This is the port.
      - WARN web.http.public.path: Property set to 'warn if overriden' value=/api/public. Documentation: API Group 'Public' contains public data plane API endpoints. This is the base path.
      - WARN web.http.public.port: Property set to 'warn if overriden' value=8184. Documentation: API Group 'Public' contains public data plane API endpoints. This is the port.
  2025-08-17 21:21:24,273 [WARN] Log4jMonitor - Config group web.http.default has been deprecated, please configure the default api context under web.http
  SLF4J(W): No SLF4J providers were found.
  SLF4J(W): Defaulting to no-operation (NOP) logger implementation
  SLF4J(W): See https://www.slf4j.org/codes.html#noProviders for further details.
  2025-08-17 21:21:25,486 [WARN] Log4jMonitor - No TokenDecorator was registered. The 'scope' field of outgoing protocol messages will be empty
  2025-08-17 21:21:26,215 [INFO] FlywayExecutor - Database: jdbc:postgresql://postgres.default.svc.cluster.local:5432/edc_consumer (PostgreSQL 15.5)
  2025-08-17 21:21:26,305 [INFO] JdbcTableSchemaHistory - Schema history table "public"."flyway_schema_history_sovity" does not exist yet
  2025-08-17 21:21:26,311 [INFO] DbValidate - Successfully validated 3 migrations (execution time 00:00.041s)
  2025-08-17 21:21:26,332 [INFO] Flyway - All configured schemas are empty; baseline operation skipped. A baseline or migration script with a lower version than the baseline version may execute if available. Check the Schemas parameter if this is not intended.
  2025-08-17 21:21:26,340 [INFO] JdbcTableSchemaHistory - Creating Schema History table "public"."flyway_schema_history_sovity" ...
  2025-08-17 21:21:26,634 [INFO] DbMigrate - Current version of schema "public": << Empty Schema >>
  2025-08-17 21:21:26,680 [INFO] DbMigrate - Migrating schema "public" to version "11.0.0 - Release 11.0.0 CE"
  2025-08-17 21:21:27,216 [INFO] DbMigrate - Migrating schema "public" to version "13.0.0 - Release 13.0.0 CE"
  2025-08-17 21:21:27,282 [INFO] DbMigrate - Migrating schema "public" to version "14.0.0 - Release 14.0.0 CE"
  2025-08-17 21:21:27,398 [INFO] DbMigrate - Successfully applied 3 migrations to schema "public", now at version v14.0.0 (execution time 00:00.554s)
  2025-08-17 21:21:28,034 [INFO] Log4jMonitor - S3: edc.aws.access.key and edc.aws.secret.access.key were not found in the vault, DefaultCredentialsProvider will be used
  2025-08-17 21:21:31,591 [WARN] Log4jMonitor - Regenerated keys: private key alias = transfer-proxy-private, certificate alias = transfer-proxy-public
  2025-08-17 21:21:31,811 [INFO] Log4jMonitor - Creating Always True Policy Definition.
  2025-08-17 21:21:31,992 [INFO] Log4jMonitor - Data Plane Instance created: 'DataPlaneInstanceDto(id=https://edc-consumer.data-container.net/api/public, allowedTransferTypes=[HttpData-PUSH, HttpData-PULL, AmazonS3-PUSH], allowedSourceTypes=[HttpData, HttpProxy, HttpPush, AzureStorage, AmazonS3], allowedDestTypes=[HttpData, HttpProxy, HttpPush, AzureStorage, AmazonS3], dpPublicApiUrl=https://edc-consumer.data-container.net/api/public, dpDataflowsEndpoint=https://edc-consumer.data-container.net:8183/control/v1/dataflows)
  2025-08-17 21:21:31,994 [INFO] Log4jMonitor - 114 service extensions started
  2025-08-17 21:21:31,995 [INFO] Log4jMonitor - Runtime 0198b9e8-93c9-71be-89e6-492097cf79b0 ready
  ```
* apply `service.yaml` / `ingress.yaml` / `certificate.yaml`:
  ```bash  
  kubectl apply -f service.yaml
  kubectl apply -f ingress.yaml
  kubectl apply -f certificate.yaml
  ```

## 🔍 Verifying Deployment

### ✅ Pod Status

```bash
kubectl get pods -n edc-consumer
kubectl logs -n edc-consumer deployment/edc-consumer
```

### 🌐 API Access Test

```bash
curl -H "X-Api-Key: $PROVIDER_API_KEY" https://edc-consumer.data-container.net/management/v3/assets/1 
```

---

## 🧪 Functional Testing

Use the [Walkthrough Guide](https://edc-ce.docs.sovity.de/frontend/walkthrough-guide) to:

- Publish assets
- Accept contract offers
- Track data transfer

[back to overview](/OwnYourData/sovity-edc-k8s-demo/blob/main/README.md)