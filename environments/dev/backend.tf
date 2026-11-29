terraform {
  backend "s3" {
    bucket = "tf-state-dev"
    key     = "dev/base-infra/terraform.tfsate"
    region = "us-east-1"
    dynamodb_table = "tf-locks"
    encrypt = true
  }
}