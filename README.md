# 🐾 PawHome GitOps – Terraform, EKS & ArgoCD

This repository (`pawhome-infra-gitops`) holds the **infrastructure (Terraform)** and **Kubernetes manifests** for PawHome. ArgoCD watches this repo and automatically deploys changes to **Amazon EKS**.

> 💻 Application source code and the CI pipeline live in: **[pawhome-app-eks-project](https://github.com/Anjali0897/pawhome-app-eks-project)**

## 📁 Repository structure

```
pawhome-infra-gitops/
├── terraform/          # EKS cluster (IaC) + .terraform.lock.hcl
├── deploy.yaml         # App Deployment + Service (LoadBalancer)
├── statefulset.yaml    # MySQL StatefulSet + services
└── README.md
```

## 🧰 Tech stack

| Purpose | Tool |
|---|---|
| Infrastructure as Code | Terraform |
| Kubernetes | Amazon EKS (`pawhome-eks`, `us-east-2`) |
| GitOps / CD | ArgoCD |
| Images | Amazon ECR (`pawhome:app`, `pawhome:db`) |

## 🔁 Flow

```
Jenkins pushes images ──▶ ECR
Update image tags here ──▶ git push ──▶ ArgoCD detects ──▶ auto-sync ──▶ EKS ──▶ Load Balancer ──▶ Users
```

---

## ✅ Prerequisites

- AWS account + IAM user with EKS, EC2, VPC, IAM permissions
- Installed: `aws cli`, `terraform`, `kubectl`, `git`
- Images already pushed to ECR by the Jenkins pipeline (see the app repo)

```bash
aws configure     # region: us-east-2
```

---

## Step 1 – Clone this repository

```bash
git clone https://github.com/Anjali0897/pawhome-infra-gitops.git
cd pawhome-infra-gitops
```

## Step 2 – Create the EKS cluster with Terraform

```bash
cd terraform
terraform init
terraform validate
terraform plan
terraform apply -auto-approve
```

Connect `kubectl`:

```bash
aws eks update-kubeconfig --region us-east-2 --name pawhome-eks
kubectl get nodes
```

**Result:** Cluster `pawhome-eks` is **Active** – Kubernetes 1.37, platform version eks.9, 1 node group, 2 nodes.

![EKS cluster](images/01-eks-cluster.png)

> 💡 Commit `.terraform.lock.hcl`. Do **not** commit `.terraform/` or `*.tfstate` (add to `.gitignore`).

## Step 3 – Confirm the images exist in ECR

The manifests pull from ECR repo `pawhome` (tags `app` and `db`).

![ECR images](images/06-ecr-images.png)

## Step 4 – Update the manifests

Edit the image URIs:

- `deploy.yaml` → `<account-id>.dkr.ecr.us-east-2.amazonaws.com/pawhome:app`
- `statefulset.yaml` → `<account-id>.dkr.ecr.us-east-2.amazonaws.com/pawhome:db`

Commit and push:

```bash
git add deploy.yaml statefulset.yaml
git commit -m "images added"
git push
```

> ⚠️ `fatal: pathspec 'deploy.yml' did not match any files` → the file is `deploy.yaml` (not `.yml`).
> `LF will be replaced by CRLF` warnings are Windows line-ending notices and are safe to ignore.

![git push](images/02-git-push.png)

## Step 5 – Install ArgoCD

```bash
kubectl create namespace argocd
kubectl apply -n argocd -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml

# Expose the UI
kubectl patch svc argocd-server -n argocd -p '{"spec": {"type": "LoadBalancer"}}'

# Get the admin password (username: admin)
kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d
```

## Step 6 – Create the ArgoCD application

UI → **New App**:

| Field | Value |
|---|---|
| Application name | `pawhome` |
| Project | `default` |
| Sync policy | **Automatic** (Prune + Self Heal) |
| Repository URL | `https://github.com/Anjali0897/pawhome-infra-gitops.git` |
| Revision | `main` |
| Path | `.` |
| Cluster URL | `https://kubernetes.default.svc` |
| Namespace | `default` |

**Result:** App **Healthy** and **Synced** to `main`. ArgoCD created:

- `pawhome-service` (LoadBalancer) → 2 `pawhome-deployment` pods
- `mysqldb` and `pawhome-mysql-headless` services → `pawhome-mysql-0` pod (StatefulSet)

![ArgoCD synced](images/03-argocd-synced.png)

## Step 7 – Verify on EKS

```bash
kubectl get pods
kubectl get svc
kubectl get statefulset
```

AWS Console → **EKS → pawhome-eks → Resources**: all workloads **Running 100%**.

| Resource | Count |
|---|---|
| Pods | 24 |
| DaemonSets | 5 |
| Deployments | 10 |
| ReplicaSets | 10 |
| StatefulSets | 2 |

![EKS workloads](images/04-eks-workloads.png)

## Step 8 – Open the application

```bash
kubectl get svc pawhome-service
```

Open the `EXTERNAL-IP` (`*.us-east-2.elb.amazonaws.com`) in your browser.

![PawHome website](images/05-pawhome-website.png)

---

## 🔁 Updating the app later

1. Jenkins builds and pushes new images to ECR (app repo).
2. Change the image tag in `deploy.yaml` / `statefulset.yaml` here and `git push`.
3. ArgoCD auto-syncs the change to EKS.

## 🧹 Cleanup (avoid AWS charges)

```bash
kubectl delete application pawhome -n argocd   # removes the Load Balancer
cd terraform
terraform destroy -auto-approve
```

## 🛠️ Troubleshooting

| Problem | Fix |
|---|---|
| `ImagePullBackOff` | Check ECR image URI/tag; node role needs `AmazonEC2ContainerRegistryReadOnly` |
| ArgoCD `OutOfSync` | Click **Refresh / Sync**; confirm repo path and branch |
| Website not loading | Wait 2–3 min for the Load Balancer; check `kubectl get svc` |

## 👩‍💻 Author

**Anjali** – PawHome DevOps project
