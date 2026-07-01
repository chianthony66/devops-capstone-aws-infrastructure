#!/bin/bash

echo "=== Destroying TaskApp Capstone Infrastructure ==="
echo "WARNING: This will delete ALL resources!"
read -p "Are you sure? (yes/no): " confirm

if [ "$confirm" != "yes" ]; then
  echo "Aborted."
  exit 1
fi

echo "Step 1: Deleting Kubernetes application..."
kubectl delete namespace taskapp --ignore-not-found
kubectl delete namespace ingress-nginx --ignore-not-found
kubectl delete namespace cert-manager --ignore-not-found

echo "Step 2: Deleting kOps cluster..."
kops delete cluster \
  --name k8s.novaracloud.online \
  --state s3://novara-capstone-kops-state-chianthony66 \
  --yes

echo "Step 3: Destroying Terraform infrastructure..."
cd terraform
terraform destroy -auto-approve

echo "=== Destruction complete ==="
echo "All AWS resources have been deleted."
