#!/usr/bin/env bash
set -euo pipefail

APP_NAME="${1:?Usage: wait-for-argocd-app.sh <app-name> [max-attempts] [sleep-seconds]}"
MAX_ATTEMPTS="${2:-30}"
SLEEP_SECONDS="${3:-10}"

echo "Waiting for ArgoCD Application '${APP_NAME}' to be created..."

for i in $(seq 1 "$MAX_ATTEMPTS"); do
  if argocd app get "$APP_NAME" --insecure --grpc-web > /dev/null 2>&1; then
    echo "Application '${APP_NAME}' found."
    break
  fi
  echo "Not yet (${i}/${MAX_ATTEMPTS}), retrying in ${SLEEP_SECONDS}s..."
  sleep "$SLEEP_SECONDS"
done

# Final check: if it still doesn't exist, fail with a clear message
if ! argocd app get "$APP_NAME" --insecure --grpc-web > /dev/null 2>&1; then
  echo "ERROR: Application '${APP_NAME}' was not created within the expected time."
  echo "Check that the root-app synced and the earlier sync-wave Applications are Healthy."
  exit 1
fi

echo "Waiting for '${APP_NAME}' to be Synced and Healthy..."
argocd app wait "$APP_NAME" --sync --health --timeout 300 --insecure --grpc-web