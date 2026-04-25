# cross-acc-1

Multi-account AWS infrastructure for a minimal Express API on ECS Fargate:
- **Shared account:** ECR repositories + Route 53 hosted zone (`casey.click`)
- **Dev account:** isolated ECS/ALB stack at `dev.casey.click`
- **Prod account:** isolated ECS/ALB stack at `prod.casey.click`

This project demonstrates cross-account ECR pull with least-privilege IAM, plus clear Dev/Prod isolation.

## Project overview

### What this repo demonstrates
- ECS Fargate pulling images from ECR in another account.
- Split IAM responsibilities:
  - execution role for image pull/logging
  - task role for app runtime identity
- DNS + ACM certificate validation across account boundaries.
- Repeatable Terraform workflow via scripts.

### Defaults used in this repo
- Region: `ap-southeast-1`
- AWS CLI profiles: `shared`, `dev`, `prod`
- Root domain: `casey.click`
- Environment domains: `dev.casey.click`, `prod.casey.click`

`FEATURE.md` asks for `cross-acc-1-` naming. Terraform variables use `cross_acc_1_` (HCL-safe), while AWS resource names keep `cross-acc-1-`.

## Architecture at a glance

```mermaid
flowchart TB
  subgraph shared["Shared AWS account"]
    ECR_DEV["ECR repo: cross-acc-1-app-dev"]
    ECR_PROD["ECR repo: cross-acc-1-app-prod"]
    DNS["Route 53 public hosted zone: casey.click"]
    POL_DEV["Repository policy principal:<br/>dev task execution role ARN"]
    POL_PROD["Repository policy principal:<br/>prod task execution role ARN"]
    ECR_DEV --- POL_DEV
    ECR_PROD --- POL_PROD
  end

  subgraph dev["Dev AWS account"]
    DEV_STACK["env-ecs module<br/>VPC + ALB + ECS + IAM + logs"]
  end

  subgraph prod["Prod AWS account"]
    PROD_STACK["env-ecs module<br/>VPC + ALB + ECS + IAM + logs"]
  end

  DEV_STACK -->|"pull dev image"| ECR_DEV
  PROD_STACK -->|"pull prod image"| ECR_PROD

  TF_SHARED["terraform/shared"]
  TF_DEV["terraform/dev"]
  TF_PROD["terraform/prod"]

  TF_DEV -->|"terraform_remote_state"| TF_SHARED
  TF_PROD -->|"terraform_remote_state"| TF_SHARED
  TF_DEV -->|"writes DNS via aws.shared provider"| DNS
  TF_PROD -->|"writes DNS via aws.shared provider"| DNS
```

## Repo layout

| Path | Purpose |
|---|---|
| [`app/`](app/) | Express app + Dockerfile |
| [`terraform/shared/`](terraform/shared/) | Shared account root (ECR + Route 53 zone) |
| [`terraform/dev/`](terraform/dev/) | Dev account root (ACM + ECS/ALB + DNS alias) |
| [`terraform/prod/`](terraform/prod/) | Prod account root (ACM + ECS/ALB + DNS alias) |
| [`terraform/modules/shared-ecr/`](terraform/modules/shared-ecr/) | ECR repos + conditional repository policies |
| [`terraform/modules/env-ecs/`](terraform/modules/env-ecs/) | Per-env networking, ALB, ECS, IAM, logs |
| [`scripts/`](scripts/) | End-to-end apply/destroy helpers |
| [`docs/`](docs/) | Detailed architecture and DNS/TLS runbooks |

## Quick start

### Prerequisites
- Three AWS accounts and credentials configured for profiles `shared`, `dev`, `prod`.
- Terraform `>= 1.5`, AWS CLI, Docker.
- Domain `casey.click` managed at Namecheap.

Profile reminder:
- `~/.aws/config` uses `[profile shared]` style.
- `~/.aws/credentials` uses `[shared]` style.

### Apply flow (recommended)
Run from repo root:

```bash
./scripts/apply-all.sh
```

`apply-all.sh` intentionally stops after shared apply + image push. Then:
1. Update `casey.click` nameservers in Namecheap to Route 53 values from step 1.
2. Wait for public DNS delegation.
3. Continue:
   - `./scripts/apply-step-03-dev-prod.sh`
   - `./scripts/apply-step-04-shared-policies.sh`
4. Optional if tasks need a fresh pull:
   - `./scripts/apply-step-05-force-deployment.sh`

Step 3 includes a DNS delegation guard (checks live NS vs `terraform/shared` output). Bypass only intentionally with `SKIP_DNS_DELEGATION_CHECK=1`.

### Script environment overrides

| Variable | Default |
|---|---|
| `CROSS_ACC_1_PROFILE_SHARED` | `shared` |
| `CROSS_ACC_1_PROFILE_DEV` | `dev` |
| `CROSS_ACC_1_PROFILE_PROD` | `prod` |
| `CROSS_ACC_1_REGION` | `ap-southeast-1` |
| `AUTO_APPROVE` | `1` |
| `SKIP_DNS_DELEGATION_CHECK` | `0` |

Set `AUTO_APPROVE=0` for interactive Terraform apply/destroy prompts.

## Provisioning flow

```mermaid
flowchart LR
  S1["1. apply-step-01-shared.sh<br/>Create hosted zone + ECR repos"]
  S2["2. apply-step-02-docker-push.sh<br/>Build and push latest image tags"]
  MANUAL["Manual checkpoint<br/>Delegate casey.click NS at Namecheap<br/>Wait for propagation"]
  S3["3. apply-step-03-dev-prod.sh<br/>Verify NS delegation, then apply dev/prod"]
  S4["4. apply-step-04-shared-policies.sh<br/>Apply shared with dev/prod execution-role ARNs"]
  S5["5. apply-step-05-force-deployment.sh<br/>Optional ECS force new deployment"]

  S1 --> S2 --> MANUAL --> S3 --> S4 --> S5
```

## Verification checklist

- `http://dev.casey.click/health` redirects to HTTPS.
- `https://dev.casey.click/health` and `https://prod.casey.click/health` return success.
- `https://dev.casey.click/api/hello` and `https://prod.casey.click/api/hello` return app responses.
- Shared account ECR repository policies allow only the matching execution role ARN per environment.
- Shared Route 53 zone has ACM validation records and aliases for both env subdomains.

## Destroy

Destroy workload accounts before shared:
1. `./scripts/destroy-step-01-dev.sh`
2. `./scripts/destroy-step-02-prod.sh`
3. `./scripts/destroy-step-03-shared.sh`

Or run `./scripts/destroy-all.sh`.
