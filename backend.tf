
terraform {
  backend "s3" {
    bucket       = "my-first-tf-bucket-54165315"
    key          = "github-actions-project/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}
