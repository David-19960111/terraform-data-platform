terraform {
  backend "s3" {
    key     = "dev/base-infra/terraform.tfsate"
    encrypt = true
  }
}