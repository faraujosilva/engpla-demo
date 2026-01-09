# Platform MVP - Control Plane IaC

Self-service infrastructure platform using HCP Terraform as Kubernetes control plane.

## Architecture

```
┌─────────────┐     ┌──────────────────┐     ┌─────────────────┐
│  Developer  │────▶│   GitHub Actions │────▶│      EKS        │
│  (values)   │     │    (CI/CD)       │     │   (Helm/K8s)    │
└─────────────┘     └──────────────────┘     └─────────────────┘
                                                     │
                                                     ▼
                                            ┌─────────────────┐
                                            │  HCP Terraform  │
                                            │   Operator      │
                                            └─────────────────┘
                                                     │
                                                     ▼
                                            ┌─────────────────┐
                                            │  HCP Terraform  │
                                            │  (Workspaces)   │
                                            └─────────────────┘
                                                     │
                                                     ▼
                                            ┌─────────────────┐
                                            │   AWS / Azure   │
                                            │  (Resources)    │
                                            └─────────────────┘
```

## Repository Structure

```
control_plane_iac/
├── .github/workflows/      # CI/CD pipelines
│   ├── deploy-app.yaml     # Deploy apps when values change
│   └── validate-chart.yaml # Lint/test chart changes
│
├── bootstrap/terraform/    # EKS cluster infrastructure
│
├── charts/app/             # Platform Helm chart (infra-aware)
│   ├── Chart.yaml
│   ├── values.yaml
│   └── templates/
│       ├── deployment.yaml
│       ├── service.yaml
│       └── infra-*.yaml    # Workspace CRs
│
├── apps/                   # Application deployments (GitOps)
│   ├── demo-app/
│   │   └── values.yaml
│   └── my-service/
│       └── values.yaml
│
├── modules/                # Terraform modules (HCP registry)
│
└── argocd/                 # ArgoCD applications (optional)
```

## Quick Start

### 1. Prerequisites

- AWS CLI configured
- kubectl configured for EKS
- Helm 3.x
- HCP Terraform account (org: plathub)

### 2. Deploy an Application

Create a new app by adding a values file:

```bash
mkdir -p apps/my-service
cat > apps/my-service/values.yaml << 'EOF'
app:
  name: my-service
  team: backend

image:
  repository: my-registry/my-service
  tag: v1.0.0

replicaCount: 3

# Request infrastructure
infrastructure:
  enabled: true
  terraform:
    organization: plathub

  storage:
    enabled: true
    flavor: standard
    size: 20Gi

  database:
    enabled: true
    engine: postgres
    flavor: medium
EOF
```

Push to main branch - GitHub Actions will:
1. Validate the Helm template
2. Deploy to EKS
3. Create Workspace CR → HCP Terraform provisions resources

### 3. Infrastructure Flavors

Developers choose **capacity/performance**, platform chooses **cloud provider**.

#### Storage Flavors
| Flavor | Use Case | AWS | Azure |
|--------|----------|-----|-------|
| `standard` | General purpose | S3 Standard | Blob Hot |
| `premium` | High IOPS | S3 Express | Premium Blob |
| `economy` | Infrequent access | S3 IA | Blob Cool |
| `archive` | Long-term storage | Glacier | Blob Archive |

#### Database Flavors
| Flavor | Specs | Use Case |
|--------|-------|----------|
| `small` | 2 vCPU, 4GB | Dev/test |
| `medium` | 4 vCPU, 8GB | Light prod |
| `large` | 8 vCPU, 32GB | Production |
| `xlarge` | 16 vCPU, 64GB | High demand |

## GitHub Actions Secrets Required

| Secret | Description |
|--------|-------------|
| `AWS_ACCESS_KEY_ID` | AWS credentials for EKS |
| `AWS_SECRET_ACCESS_KEY` | AWS credentials |
| `TF_API_TOKEN` | HCP Terraform token |

## Manual Deployment

```bash
# Deploy specific app
helm upgrade --install my-service ./charts/app \
  -f ./apps/my-service/values.yaml \
  -n my-service \
  --create-namespace

# Check Workspace status
kubectl get workspaces -n terraform-operator-system

# Check HCP Terraform
# Visit: https://app.terraform.io/app/plathub/workspaces
```

## Links

- [HCP Terraform Operator Docs](https://developer.hashicorp.com/terraform/cloud-docs/integrations/kubernetes)
- [Helm Chart Values](./charts/app/values.yaml)
