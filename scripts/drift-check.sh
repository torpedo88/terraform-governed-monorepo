#!/usr/bin/env bash
set -euo pipefail

ENVIRONMENT="${1:?Usage: drift-check.sh <environment>}"
REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
ENV_DIR="${REPO_ROOT}/environments/${ENVIRONMENT}"

if [ ! -d "$ENV_DIR" ]; then
  echo "Error: Environment directory not found: ${ENV_DIR}"
  exit 1
fi

echo "=== Drift check for environment: ${ENVIRONMENT} ==="

cd "$ENV_DIR"

echo "Initializing Terraform..."
terraform init -input=false -no-color

echo "Running plan to detect drift..."
PLAN_EXIT_CODE=0
terraform plan -detailed-exitcode -no-color -out=tfplan 2>&1 | tee /tmp/drift-"${ENVIRONMENT}".txt || PLAN_EXIT_CODE=$?

case $PLAN_EXIT_CODE in
  0)
    echo "No drift detected in ${ENVIRONMENT}."
    echo "drift_detected=false" >> "$GITHUB_OUTPUT"
    ;;
  1)
    echo "Error running terraform plan for ${ENVIRONMENT}."
    echo "drift_detected=false" >> "$GITHUB_OUTPUT"
    exit 1
    ;;
  2)
    echo "Drift detected in ${ENVIRONMENT}!"
    echo "drift_detected=true" >> "$GITHUB_OUTPUT"
    ;;
esac

# Clean up plan file
rm -f tfplan
