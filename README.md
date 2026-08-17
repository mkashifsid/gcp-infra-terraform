# gcp-infra-terraform

Terraform for the GKE + Cloud SQL + networking + CI/CD identity plumbing.
Deploys are handled by the separate `gcp-app` repo — this repo never
touches Deployments/Services/Ingress.

## Repo layout

```
network.tf                 VPC, subnet, Cloud NAT, private services access
gke.tf                      GKE cluster + autoscaling node pool (min 2, max 3)
cloudsql.tf                 Cloud SQL PostgreSQL (private IP)
artifact-registry.tf        Docker repo for app images
k8s-namespaces.tf           demo-app / demo-app-staging namespaces, DB secret, static IP
workload-identity.tf        WIF pool/provider + service accounts for both repos' pipelines
.github/workflows/terraform.yml   plan on PR, apply on merge to main
```

## Bootstrap (one-time, run locally — chicken-and-egg problem)

GitHub Actions authenticates via Workload Identity Federation, but that
WIF pool/provider is itself created *by* this Terraform. So the very first
apply has to run from your machine with your own gcloud credentials:

```bash
gcloud auth application-default login

# 1. Create the GCS bucket for remote state (required — GitHub Actions runs
#    have no local state between runs)
gsutil mb -l us-central1 gs://YOUR_PROJECT_ID-tfstate
gsutil versioning set on gs://YOUR_PROJECT_ID-tfstate

# 2. Point versions.tf at it
#    edit versions.tf: backend "gcs" { bucket = "YOUR_PROJECT_ID-tfstate" ... }

cp terraform.tfvars.example terraform.tfvars
# set project_id and github_org in terraform.tfvars

terraform init
terraform apply
```

After this succeeds, grab the outputs you'll need for GitHub secrets:

```bash
terraform output workload_identity_provider
terraform output infra_ci_service_account_email
terraform output app_ci_service_account_email
terraform output artifact_registry_repo
```

## Create the GitHub repo and push

```bash
gh repo create YOUR_GH_ORG/gcp-infra-terraform --private --source=. --push
# or manually: git init, git remote add origin, git push
```

## Configure GitHub repo secrets (Settings -> Secrets and variables -> Actions)

| Secret              | Value                                                   |
|---------------------|----------------------------------------------------------|
| `WIF_PROVIDER`      | `terraform output -raw workload_identity_provider`       |
| `INFRA_CI_SA_EMAIL` | `terraform output -raw infra_ci_service_account_email`   |
| `GCP_PROJECT_ID`    | your project ID                                           |
| `GH_ORG`            | your GitHub username/org                                  |

## Configure the approval gate

Settings -> Environments -> New environment -> `infra-production` -> add
yourself as a required reviewer. This makes `terraform apply` on merges to
`main` pause for manual approval instead of running unattended.

## From here on

Every PR against `main` gets a `terraform plan` posted as a comment.
Merging to `main` triggers `terraform apply` (after the approval gate).
No more local applies needed — the repo is now the source of truth.

The `gcp-app` repo consumes `artifact_registry_repo` and the `app_ci`
service account created here — see that repo's README for its own secrets.
