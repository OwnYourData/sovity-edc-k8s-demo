#!/bin/bash

export POSTGRES_PASSWORD=""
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
