locals {
    name = "${var.project}-${var.environment}"
    tags = merge(var.tags, {Environment = var.environment, Project = var.project})
}

resource "aws_kms_key" "stream"{
    description = "KMS para ${local.name}-stream"
    enable_key_rotation = true
    tags = local.tags
}

resource "aws_kinesis_stream" "this" {
    name = "${local.name}-stream"
    shard_count = var.shard_count
    retention_period = 24
    encryption_type = "KMS"
    kms_key_id = aws_kms_key.stream.arn

    stream_mode_details {
        stream_mode = "PROVISIONED"
    }
    tags = local.tags
}

resource "aws_cloudwatch_log_group" "firehose" {
    name = "/aws/kinesisfirehose/${local.name}"
    retention_in_days = 7
    tags = local.tags
}

resource "aws_cloudwatch_log_stream" "firehose" {
    name = "S3Delivery"
    log_group_name = aws_cloudwatch_log_group.firehose.name 
}

#-------IAM-------
data "aws_iam_policy_document" "assume" {
    statement {
        actions = ["sts:AssumeRole"]
        principals {
            type = "Service"
            identifiers = ["firehose.amazonaws.com"]
        }
    }
}

resource "aws_iam_role" "firehose" {
    name = "${local.name}-firehose-role"
    assume_role_policy = data.aws_iam_policy_document.assume.json 
    tags = local.tags 
}

data "aws_iam_policy_document" "firehose" {
    statement {
        sid = "ReadKinesis"
        actions = [
            "kinesis:DescribeStream",
            "kinesis:GetShardIterator",
            "kinesis:GetRecords",
            "kinesis:ListShards"
        ]
        resources = [aws_kinesis_stream.this.arn]
    }
    statement {
        sid = "DecryptStream"
        actions = ["kms:Decrypt", "kms:GenerateDataKey"]
        resources = [aws_kms_key.stream.arn]
    } 
    statement {
        sid = "WriteS3"
        actions = [
            "s3:AbortMultipartUpload", 
            "s3:GetBucketLocation", 
            "s3:GetObject",
            "s3:ListBucket", 
            "s3:ListBucketMultipartUploads", 
            "s3:PutObject"
        ]
        resources = [var.data_lake_bucket_arn, "${var.data_lake_bucket_arn}/*"]
    }
    statement {
        sid = "WriteLogs"
        actions = [
            "logs:PutLogEvents",
            "logs:CreateLogsStream"
        ]
        resources = ["${aws_cloudwatch_log_group.firehose.arn}:*"]
    }
}

resource "aws_iam_role_policy" "firehose" {
  name   = "${local.name}-firehose-policy"
  role   = aws_iam_role.firehose.id
  policy = data.aws_iam_policy_document.firehose.json
}