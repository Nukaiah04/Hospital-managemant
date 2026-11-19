# CareFlow Hospital Management System

A full-stack project for learning DevOps, cloud engineering, and web development. It features a hospital dashboard, patient/doctor/appointment management, billing, reports, authentication with JWT, and PostgreSQL storage.

---

## AWS Cloud Architecture

The project is configured for deployment on **Amazon Web Services (AWS)**:

- **Compute & Orchestration:** Amazon Elastic Kubernetes Service (EKS)
- **Container Registry:** Amazon Elastic Container Registry (ECR)
- **Database:** Amazon RDS PostgreSQL 16
- **CI/CD Automation:** GitHub Actions (`.github/workflows/`)
- **Infrastructure as Code (IaC):** Terraform (`infra/terraform/`)
- **Ingress / Load Balancer:** AWS Network Load Balancer (NLB) provisioned via Kubernetes Service

For a complete step-by-step setup guide, see [AWS Migration Guide](file:///c:/Users/Nukaiah.Yalagala/OneDrive%20-%20BLUE%20CLOUD%20SOFTECH%20SOLUTIONS%20LIMITED/Documents/New%20project/AWS_MIGRATION_GUIDE.md).

---

## Run Locally

1. Install [Node.js 20+](https://nodejs.org/) and PostgreSQL 16+.
2. Create a database named `hospital_db` and a matching user, or use Docker below.
3. Copy `.env.example` to `.env` and set `DATABASE_URL` for your database.
4. Run `npm install`.
5. Run `npm start`.
6. Open `http://localhost:3000`.

For automatic restart while developing, use `npm run dev`.

---

## Run with Docker

```bash
docker compose up --build
```

Open `http://localhost:3000`. This starts both the application and PostgreSQL. Stop it with `docker compose down`; your database data remains in the Docker volume. To delete all database data too, run `docker compose down -v`.

---

## Deploying to AWS

### 1. Provision Infrastructure with Terraform
```bash
cd infra/terraform
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your AWS region & DB password
terraform init
terraform apply
```

### 2. Connect to EKS & Deploy Secrets
```bash
aws eks update-kubeconfig --region ap-southeast-2 --name hospital-management-staging-eks
kubectl create namespace hospital-staging
cp k8s/secrets.example.yaml k8s/secrets.yaml
# Edit k8s/secrets.yaml with your RDS URL and JWT secret
kubectl apply -f k8s/secrets.yaml -n hospital-staging
```

### 3. CI/CD with GitHub Actions
Add your `AWS_ACCESS_KEY_ID` and `AWS_SECRET_ACCESS_KEY` to your GitHub Repository Secrets. The following workflows automatically run:
- Push to `develop`: Runs automated tests and builds/pushes container images to ECR.
- Push to `staging`: Deploys to the `hospital-staging` namespace on EKS.
- Push to `main`: Deploys to `hospital-production` with rolling updates and auto-rollback on failure.

---

## API Endpoints

- `GET /api/health` — health check for Docker/Kubernetes monitoring
- `POST /api/auth/login` — user authentication
- `GET`, `POST /api/patients`
- `DELETE /api/patients/:id`
- `GET /api/doctors`
- `GET`, `POST /api/appointments`
- `DELETE /api/appointments/:id`
- `GET`, `POST /api/bills`
- `DELETE /api/bills/:id`
- `GET /api/reports/billing` — total billed, collected payments, and balances

---

## Login and Roles

The application requires sign-in. A new database initializes with these demo accounts:

| Role | Email | Password | Access |
| --- | --- | --- | --- |
| Admin | `admin@careflow.local` | `Admin@123` | Full access, including deleting patients |
| Receptionist | `reception@careflow.local` | `Admin@123` | Patients, appointments, and billing |
| Doctor | `doctor@careflow.local` | `Admin@123` | Read-only dashboard and patient information |

> Change these demo passwords before using real patient data. Set a long random `JWT_SECRET` in your production environment.
