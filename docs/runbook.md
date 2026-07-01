# Runbook - Operational Procedures

## Author: Anthony Chidi
## Program: TS Academy DevOps Engineering 2026

## 1. Prerequisites
- AWS CLI configured (aws configure)
- kubectl installed
- kops installed
- Terraform installed
- Docker installed

## 2. Deploy Infrastructure (Terraform)

cd terraform
terraform init
terraform plan
terraform apply

## 3. Create Kubernetes Cluster

kops create cluster \
  --name k8s.novaracloud.online \
  --state s3://novara-capstone-kops-state-chianthony66 \
  --zones us-east-1a \
  --control-plane-size t3.small \
  --node-count 2 \
  --node-size t3.small \
  --topology private \
  --networking calico \
  --api-loadbalancer-class classic \
  --yes

## 4. Validate Cluster

kops validate cluster \
  --name k8s.novaracloud.online \
  --state s3://novara-capstone-kops-state-chianthony66 \
  --wait 15m

## 5. Deploy Application

kubectl apply -f k8s/secrets/
kubectl apply -f k8s/postgres/
kubectl apply -f k8s/backend/
kubectl apply -f k8s/frontend/
kubectl apply -f k8s/cluster-issuer.yaml
kubectl apply -f k8s/ingress.yaml

## 6. Verify Application

curl -I https://taskapp.novaracloud.online
curl https://api.novaracloud.online/api/health

Expected:
{"database":"connected","status":"healthy"}

## 7. Check Pod Status

kubectl get pods -n taskapp
kubectl get pods -n ingress-nginx
kubectl get certificate -n taskapp

## 8. View Logs

kubectl logs -n taskapp deployment/backend
kubectl logs -n taskapp deployment/frontend
kubectl logs -n taskapp deployment/postgres

## 9. Scale Application

kubectl scale deployment/backend --replicas=3 -n taskapp
kubectl scale deployment/frontend --replicas=3 -n taskapp

## 10. Zero-Downtime Update

kubectl set image deployment/backend \
  backend=849287542479.dkr.ecr.us-east-1.amazonaws.com/taskapp-backend:v2 \
  -n taskapp

kubectl rollout status deployment/backend -n taskapp

## 11. Rollback Deployment

kubectl rollout undo deployment/backend -n taskapp
kubectl rollout undo deployment/frontend -n taskapp

## 12. Rotate Database Password

kubectl create secret generic postgres-secret \
  --from-literal=POSTGRES_PASSWORD=newpassword \
  --namespace taskapp \
  --dry-run=client -o yaml | kubectl apply -f -

kubectl rollout restart deployment/postgres -n taskapp
kubectl rollout restart deployment/backend -n taskapp

## 13. Troubleshoot ELB Health

aws elb describe-instance-health \
  --load-balancer-name api-k8s-novaracloud-onlin-5bb00v

## 14. SSH into Control Plane (via EC2 Instance Connect)

ssh -i ~/.ssh/id_ed25519 \
  -o ProxyCommand='aws ec2-instance-connect open-tunnel \
  --instance-id INSTANCE_ID' \
  ubuntu@PRIVATE_IP

## 15. Destroy Everything (Cleanup)

kubectl delete namespace taskapp
kubectl delete namespace ingress-nginx
kubectl delete namespace cert-manager

kops delete cluster \
  --name k8s.novaracloud.online \
  --state s3://novara-capstone-kops-state-chianthony66 \
  --yes

cd terraform
terraform destroy
