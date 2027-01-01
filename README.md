# Terraform CI/CD on AWS with GitHub Actions

[![Terraform CI/CD](https://github.com/nandan0302/github-actions-project/actions/workflows/terraform.yml/badge.svg)](https://github.com/nandan0302/github-actions-project/actions/workflows/terraform.yml)
[![Terraform Destroy](https://github.com/nandan0302/github-actions-project/actions/workflows/terraform-destroy.yml/badge.svg)](https://github.com/nandan0302/github-actions-project/actions/workflows/terraform-destroy.yml)

A hands-on Infrastructure as Code project that provisions an AWS EC2 instance with Terraform and automates validation, planning, approval, deployment, and controlled teardown using GitHub Actions.

## Project overview

This project demonstrates a Terraform workflow integrated with GitHub Actions. GitHub Actions authenticates to AWS through GitHub OIDC and an IAM role, while Terraform stores its state remotely in an S3 bucket.

### Architecture

```mermaid
flowchart LR
    Dev[Developer] -->|git push| Repo[GitHub repository]
    Repo --> Actions[GitHub Actions]
    Actions -->|OIDC token| IAM[AWS IAM role]
    IAM -->|temporary credentials| Plan[Terraform init / validate / plan]
    Plan -->|remote state + lock| S3[(Amazon S3 backend)]
    Plan --> Approval{DEV environment approval}
    Approval -->|approved| Apply[Terraform apply]
    Apply --> EC2[(Amazon EC2)]
    
    Dispatch[Manual workflow_dispatch] --> DestroyPlan[Terraform destroy plan]
    DestroyPlan --> DestroyApproval{DEV approval}
    DestroyApproval -->|approved| Destroy[Terraform destroy]
    Destroy --> EC2
```

## What this project implements

- **Infrastructure as Code:** provisions an EC2 instance using Terraform.
- **Remote state:** stores Terraform state in Amazon S3.
- **State locking:** uses the S3 backend lockfile feature (`use_lockfile = true`).
- **State recovery:** S3 bucket versioning is enabled on the configured backend bucket.
- **CI checks:** runs Terraform formatting and validation in GitHub Actions.
- **OIDC authentication:** exchanges a GitHub-issued OIDC token for temporary AWS credentials; no long-lived AWS access keys are stored in GitHub repository secrets.
- **Deployment approval:** the Terraform Apply job uses the GitHub Environment named `DEV` and waits for its configured protection rule.
- **Controlled teardown:** a separate manually triggered workflow plans and, after approval, applies a Terraform destroy plan.

## Technology stack

| Technology | Purpose |
|---|---|
| Terraform | Define and manage AWS infrastructure |
| AWS EC2 | Compute instance provisioned by Terraform |
| Amazon S3 | Remote Terraform state and lockfile |
| AWS IAM + OIDC | Federated authentication and authorization |
| GitHub Actions | CI/CD automation |
| GitHub Environments | Deployment approval gate |

## Repository structure

```text
.
├── .github/
│   └── workflows/
│       ├── terraform.yml          # Validate, plan, approval, apply
│       └── terraform-destroy.yml  # Manual destroy workflow
├── backend.tf                     # S3 remote backend configuration
├── main.tf                        # EC2 resource
├── output.tf                      # Terraform outputs
├── providers.tf                   # AWS provider configuration
├── variables.tf                   # Input variables
├── versions.tf                    # Terraform/provider constraints
├── .terraform.lock.hcl            # Provider dependency lock file
├── .gitignore
└── README.md
```

## How the deployment workflow works

The workflow in `.github/workflows/terraform.yml` runs on pushes to `main` and pull requests targeting `main`.

1. Checks out the repository and installs the configured Terraform CLI version.
2. Initializes Terraform. Pull requests initialize without the remote backend; pushes to `main` initialize the S3 backend using AWS credentials.
3. Runs `terraform fmt -check -recursive` and `terraform validate`.
4. On a push to `main`, creates and uploads a saved Terraform plan.
5. The Apply job waits for approval through the `DEV` GitHub Environment.
6. After approval, the job downloads and applies the saved plan.

## How the destroy workflow works

The workflow in `.github/workflows/terraform-destroy.yml` is started manually:

1. Open **Actions** in the GitHub repository.
2. Select **Terraform Destroy Pipeline**.
3. Choose the `main` branch and run the workflow.
4. Review the destroy plan from the first job.
5. The second job waits for approval through the `DEV` environment.
6. After approval, it creates a final saved destroy plan and applies it.

> **Warning:** Approving the destroy job permanently removes the Terraform-managed resources in the plan. Review the resources carefully before approving. Do not delete the S3 backend bucket or its state/lock objects as part of ordinary application teardown.

## Prerequisites

- An AWS account and AWS CLI configured locally for verification.
- Terraform CLI (the GitHub Actions workflows currently use version `1.17.3`).
- A GitHub repository with Actions enabled.
- An S3 bucket in the configured AWS region, with bucket versioning enabled.
- An AWS IAM OIDC identity provider for `token.actions.githubusercontent.com`.
- An IAM role trusted by the repository's GitHub OIDC subject claims.
- A GitHub Environment named exactly `DEV`, with deployment protection configured.

## AWS and GitHub configuration

Before using this repository in another account, review and update the AWS role ARN and region in both workflow files.

The IAM role trust relationship must allow:
- The repository's branch subject for the plan job on `main`.
- The repository's environment subject for jobs using the `DEV` environment.
- The OIDC audience `sts.amazonaws.com`.

The role also needs permissions for the Terraform backend and the resources managed by the configuration. The lab originally used broad S3 and EC2 managed permissions; these are convenient for learning but are **not least-privilege production permissions**. Restrict them before using this pattern in a real environment.

The S3 backend settings are in `backend.tf`. The bucket name, state key, and region must match a bucket you control. Never commit Terraform state files, AWS credentials, or secret variable files.

## Run Terraform locally

From the repository root:

```bash
terraform init
terraform fmt -check -recursive
terraform validate
terraform plan
```

Use `terraform apply` only when you intentionally want to create or update the infrastructure. Use the GitHub Actions approval workflow for the automated deployment path.

## Important notes

- The EC2 AMI ID in `main.tf` is region-specific. Confirm that it is available in the selected AWS region before deploying.
- EC2, EBS volumes, public IPv4 addresses, and other AWS resources may incur charges. Stop or destroy lab resources when they are no longer needed.
- Keep the S3 backend bucket separate from the resources managed by this Terraform configuration.
- A successful Terraform plan does not create infrastructure; the Apply job does that after approval.
- The destroy workflow is separate from the deployment workflow and must be triggered manually.

## Learning outcomes

By building this project, I practised Terraform state management, AWS IAM, GitHub OIDC federation, GitHub Actions jobs and artifacts, environment-based approvals, infrastructure deployment, and controlled teardown.

---

**Author:** [nandan0302](https://github.com/nandan0302)
