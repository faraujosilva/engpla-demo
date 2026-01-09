#!/bin/bash
# HCP Terraform Operator Installation Script

set -e

NAMESPACE="terraform-operator-system"
RELEASE_NAME="terraform-operator"
CHART_VERSION="2.5.0"

echo "==> Creating namespace..."
kubectl apply -f namespace.yaml

echo "==> Creating HCP Terraform credentials secret..."
echo "NOTE: Replace \${HCP_TERRAFORM_TOKEN} in secret.yaml with your actual token first!"
kubectl apply -f secret.yaml

echo "==> Adding HashiCorp Helm repository..."
helm repo add hashicorp https://helm.releases.hashicorp.com
helm repo update

echo "==> Installing HCP Terraform Operator..."
helm upgrade --install ${RELEASE_NAME} hashicorp/terraform-cloud-operator \
  --namespace ${NAMESPACE} \
  --version ${CHART_VERSION} \
  --values helm-values.yaml \
  --wait

echo "==> Verifying installation..."
kubectl get pods -n ${NAMESPACE}

echo "==> HCP Terraform Operator installed successfully!"
echo ""
echo "Next steps:"
echo "1. Create a Workspace CR to test: kubectl apply -f example-workspace.yaml"
echo "2. Check operator logs: kubectl logs -n ${NAMESPACE} -l app.kubernetes.io/name=terraform-cloud-operator"
