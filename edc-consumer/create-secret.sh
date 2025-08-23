#!/bin/bash

export POSTGRES_PASSWORD=""
export CONSUMER_API_KEY=$(openssl rand -hex 32)
if [ -z "$CONSUMER_API_KEY" ]; then
  echo "❌ Error: CONSUMER_API_KEY environment variable is not set."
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
