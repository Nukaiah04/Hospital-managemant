# GCP to AWS Migration Guide - CareFlow Hospital Management System

This guide outlines the migration from Google Cloud Platform (GCP - Cloud Build, Artifact Registry, GKE, Cloud SQL) to **Amazon Web Services (AWS - GitHub Actions, ECR, EKS, RDS PostgreSQL)**.

---

## 1. Architecture Comparison

| Component | Previous GCP Architecture | New AWS Architecture |
| :--- | :--- | :--- |
| **Source Code & CI/CD** | Cloud Build (`cloudbuild/*.yaml`) | GitHub Actions (`.github/workflows/*.yml`) |
| **Container Registry** | GCP Artifact Registry (`pkg.dev`) | Amazon ECR (`<account_id>.dkr.ecr.<region>.amazonaws.com`) |
| **Container Orchestration**| Google Kubernetes Engine (GKE) | Amazon Elastic Kubernetes Service (EKS) |
| **Relational Database** | Google Cloud SQL (PostgreSQL) | Amazon RDS PostgreSQL 16 |
| **Ingress & Networking** | GKE LoadBalancer Service | AWS Network Load Balancer (NLB via EKS Service) |
| **Infrastructure as Code** | Manual / GCP Console | Terraform (`infra/terraform/`) |

---

## 2. Directory Structure

```text
├── .github/
│   └── workflows/
│       ├── ci-develop.yml          # CI test and push to ECR for 'develop'
│       ├── deploy-staging.yml      # CI/CD pipeline to deploy to EKS staging
│       └── deploy-production.yml   # CI/CD pipeline to deploy to EKS production
├── infra/
│   └── terraform/                  # Full AWS IaC (VPC, ECR, RDS, EKS)
│       ├── ecr.tf
│       ├── eks.tf
│       ├── outputs.tf
│       ├── rds.tf
│       ├── terraform.tfvars.example
│       ├── variables.tf
│       ├── versions.tf
│       └── vpc.tf
├── k8s/
│   ├── production.yaml             # EKS Production Deployment & Service
│   ├── secrets.example.yaml        # Template for DB connection string & JWT secret
│   └── staging.yaml                # EKS Staging Deployment & Service
├── Dockerfile                      # Application Docker build definition
└── server.js                       # Express.js application entry point
```

---

## 3. Step-by-Step Deployment Instructions

### Step 3.1: Provision AWS Infrastructure with Terraform

1. Navigate to the terraform directory:
   ```bash
   cd infra/terraform
   ```
2. Create your `terraform.tfvars` from the example:
   ```bash
   cp terraform.tfvars.example terraform.tfvars
   ```
3. Set your preferred AWS region, database password, and settings in `terraform.tfvars`.
4. Initialize and apply Terraform:
   ```bash
   terraform init
   terraform plan
   terraform apply
   ```
5. Take note of the outputs:
   - `ecr_repository_url`
   - `eks_cluster_name`
   - `rds_endpoint`

---

### Step 3.2: Connect `kubectl` to your EKS Cluster

Run the AWS CLI command displayed in the Terraform output:
```bash
aws eks update-kubeconfig --region ap-southeast-2 --name hospital-management-staging-eks
```

Verify connection:
```bash
kubectl get nodes
```

---

### Step 3.3: Configure Kubernetes Secrets

1. Copy the example secrets file:
   ```bash
   cp k8s/secrets.example.yaml k8s/secrets.yaml
   ```
2. Edit `k8s/secrets.yaml` with your RDS credentials and namespace:
   ```yaml
   apiVersion: v1
   kind: Secret
   metadata:
     name: hospital-app-secrets
     namespace: hospital-staging # or hospital-production
   type: Opaque
   stringData:
     DATABASE_URL: postgresql://hospital_user:<YOUR_DB_PASSWORD>@<YOUR_RDS_ENDPOINT>:5432/hospital_db?sslmode=require
     JWT_SECRET: <YOUR_SECURE_RANDOM_JWT_SECRET>
   ```
3. Create the namespace and apply the secret:
   ```bash
   kubectl create namespace hospital-staging
   kubectl apply -f k8s/secrets.yaml -n hospital-staging
   ```

---

### Step 3.4: Set Up GitHub Actions Secrets

In your GitHub repository (`Settings > Secrets and variables > Actions > Repository secrets`), add the following secrets:

- `AWS_ACCESS_KEY_ID`: IAM user access key with ECR and EKS deploy permissions
- `AWS_SECRET_ACCESS_KEY`: IAM user secret access key

*(Optional: Set AWS OIDC Role authentication instead of static keys for enterprise security).*

---

### Step 3.5: CI/CD Pipeline Execution

The repository is configured with 3 GitHub Actions workflows:

1. **`CI - Develop`**:
   - Triggers on push or PR to `develop`.
   - Runs automated unit tests (`node --test`).
   - Builds Docker image and pushes to ECR tagged with commit SHA and `develop-latest`.

2. **`Deploy to Staging`**:
   - Triggers on push to `staging`, `release/*`, or manual trigger (`workflow_dispatch`).
   - Runs tests, builds and pushes to ECR.
   - Deploys manifests to `hospital-staging` namespace on EKS.
   - Waits for rollout to complete successfully.

3. **`Deploy to Production`**:
   - Triggers on push to `main` or manual trigger.
   - Deploys with 2 replicas, rolling updates (`maxSurge: 1, maxUnavailable: 0`).
   - Automatically initiates `kubectl rollout undo` if the deployment fails or times out.

---

### Step 3.6: Verify and Access the Application

Check the status of your services in EKS:
```bash
kubectl get svc -n hospital-staging
```

Copy the `EXTERNAL-IP` (AWS Network Load Balancer URL) and open it in your browser:
```text
http://<EXTERNAL-IP>
```
To test health:
```bash
curl http://<EXTERNAL-IP>/api/health
```
You should see:
```json
{"status":"ok","service":"hospital-management-system","database":"connected"}
```

