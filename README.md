# PawHome infra
Kubernetes manifests (repo root, watched by Argo CD with path `.`) and Terraform (`terraform/`) for the PawHome app (`pawhome-app` repo).
1. `cd terraform && terraform init && terraform apply` then `aws eks update-kubeconfig --name pawhome-eks --region us-east-2`
2. Replace `<account-id>` in `deploy.yaml` and `statefulset.yaml`; create ECR repo `pawhome`.
3. Install Argo CD (`kubectl apply -n argocd --server-side --force-conflicts -f <install.yaml>`) and point an Application at this repo, path `.`.
Cleanup: delete the Argo CD app and `pawhome-service` first, wait for the load balancer to vanish, then `terraform destroy`.

Network: 2 public subnets (load balancers, NAT) and 2 private subnets (nodes). The NAT gateway adds about $0.045/hour. Destroy the cluster when idle.
