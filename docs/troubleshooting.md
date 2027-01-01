# Troubleshooting notes

This document records issues encountered while building the Terraform + GitHub Actions project.

## 1. S3 backend returned 403 Forbidden

**Symptom**

Terraform initialized the S3 backend but could not access the configured state object.

**What to check**

- Confirm the GitHub Actions job assumed the intended IAM role using `aws sts get-caller-identity`.
- Confirm the role has the required S3 permissions for the bucket, state object, and lockfile.
- Check bucket policies, permissions boundaries, organization policies, and KMS key policies for explicit denies.
- Confirm the backend bucket and region are correct.

A later `HeadObject` response of 404 means the requested object key was not found; it is different from the earlier 403 access-denied response. A state object may not exist until Terraform writes state.

## 2. OIDC role assumption failed after adding a GitHub Environment

**Symptom**

GitHub Actions reported that it was not authorized to perform `sts:AssumeRoleWithWebIdentity`.

**Cause**

A job that references a GitHub Environment uses an environment-based OIDC subject. The IAM role trust policy must match the subject claim used by that job.

**What to check**

- The workflow's `environment.name` exactly matches the GitHub Environment name (this project uses `DEV`).
- The IAM role trust policy allows the repository's `environment:DEV` subject for the protected job.
- The plan job's branch subject for `main` is also allowed.
- The OIDC audience is `sts.amazonaws.com`.

Use the exact subject claim format shown in the GitHub OIDC token for your repository. Repository identity-based subject formats can differ for repositories created under newer GitHub OIDC subject-claim rules.

## 3. Destroy workflow appears successful but EC2 remains running

**What to check**

- Confirm you opened the **Terraform Destroy Pipeline**, not the regular **Terraform CI/CD Pipeline**.
- Inspect the **Terraform Destroy** job and its final step output.
- Look for Terraform's `Destroy complete!` message and the number of resources destroyed.
- Verify the EC2 instance state independently in the AWS Console or with the AWS CLI.
- Confirm the destroy workflow is using the same S3 backend bucket and state key as the deployment workflow.

A successful plan job alone does not delete resources. The approved destroy job must execute the saved destroy plan.

## Safety reminders

- Never commit AWS access keys, Terraform state, or secret variable files.
- Review every plan before approving deployment or destruction.
- Keep the remote state bucket and its versioning protected; do not remove it during ordinary application teardown.
- Replace broad lab IAM permissions with least-privilege policies before production use.
