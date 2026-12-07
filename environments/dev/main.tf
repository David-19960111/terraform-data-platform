data "aws_caller_identity" "current" {}

module "network" {
  source = "../../modules/network"

  project     = var.project
  environment = var.environment
  vpc_cidr    = var.vpc_cidr
  azs_count   = 2
}

resource "aws_s3_bucket" "lakehouse" {
  bucket = "${var.project}-${var.environment}-data-lake"
}

module "identity" {
  source = "../../modules/identity"

  project                      = var.project
  environment                  = var.environment
  data_bucket_name             = aws_s3_bucket.lakehouse.bucket
  data_prefix                  = var.data_prefix
  audit_trusted_principal_arns = ["arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"]
}

module "kinesis" {
  source = "../../modules/kinesis"

  project              = var.project
  environment          = var.environment
  data_lake_bucket_arn = module.identity.data_lake_bucket_arn
}