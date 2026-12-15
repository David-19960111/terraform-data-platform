locals {
    name = "${var.project}-${var.environment}"
    tags = merge(var.tags, {Environment = var.environment, Project = var.project})

    data_prefix = "ingesta/"
    error_prefix = "errores/"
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

#-----IAM: Productor-----

data "aws_iam_policy_document" "producer" {
    statement {
        sid = "WriteKinesis"
        actions =[
            "kinesis:PutRecord",
            "kinesis:PutRecords",
            "kinesis:DescribeStreamSummary",
            "kinesis:ListShards"
        ]
        resources = [aws_kinesis_stream.this.arn] 
    }
    statement {
        sid = "EncryptStream"
        actions = ["kms:GenerateDataKey"]
        resources = [aws_kms_key.stream.arn]
    }
}

resource "aws_iam_policy" "producer" {
    name = "${local.name}-producer-policy"
    policy = data.aws_iam_policy_document.producer.json
    tags = local.tags
}

resource "aws_iam_role_policy_attachment" "producer" {
    count = var.producer_role_name == null ? 0 : 1
    role = var.producer_role_name
    policy_arn = aws_iam_policy.producer.arn
}


#-------IAM:Firehose-------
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
        sid = "BucketAccess"
        actions = [
            "s3:GetBucketLocation", 
            "s3:ListBucket", 
            "s3:ListBucketMultipartUploads"
        ]
        resources = [var.data_lake_bucket_arn]
    }
    statement {
        sid = "WriteS3Objects"
        actions = [
            "s3:AbortMultipartUpload", 
            "s3:GetObject",
            "s3:PutObject"
        ]
        resources = [
            "${var.data_lake_bucket_arn}/${local.data_prefix}*",
            "${var.data_lake_bucket_arn}/${local.error_prefix}*"
        ]
    }
    statement {
        sid = "WriteLogs"
        actions = ["logs:PutLogEvents"]
        resources = [aws_cloudwatch_log_stream.firehose.arn]
    }
}

resource "aws_iam_role_policy" "firehose" {
  name   = "${local.name}-firehose-policy"
  role   = aws_iam_role.firehose.id
  policy = data.aws_iam_policy_document.firehose.json
}

#-----Firehose-----

resource "aws_kinesis_firehose_delivery_stream" "bronze" {
    name = "${local.name}-firehose"
    destination = "extended_s3"

    kinesis_source_configuration {
        kinesis_stream_arn = aws_kinesis_stream.this.arn 
        role_arn = aws_iam_role.firehose.arn 
    }

    extended_s3_configuration {
        role_arn = aws_iam_role.firehose.arn 
        bucket_arn = var.data_lake_bucket_arn
        prefix = "ingesta/year=!{timestamp:yyyy}/month=!{timestamp:MM}/day=!{timestamp:dd}/"
        error_output_prefix = "errores/!{firehose:error-output-type}/year=!{timestamp:yyyy}/month=!{timestamp:MM}/day=!{timestamp:dd}/"
        buffering_size = 5
        buffering_interval = 60

        cloudwatch_logging_options {
            enabled = true
            log_group_name = aws_cloudwatch_log_group.firehose.name 
            log_stream_name = aws_cloudwatch_log_stream.firehose.name 
        }
    }
    tags = local.tags 
    depends_on = [aws_iam_role_policy.firehose]
}

#-----Alarmas-----

resource "aws_cloudwatch_metric_alarm" "write_throttle" {
    alarm_name = "${local.name}-write-throughput-exceeded"
    namespace = "AWS/Kinesis"
    metric_name = "WriteProvisionedThroughputExceeded"
    dimensions = { StreamName = aws_kinesis_stream.this.name }
    statistic = "Sum"
    period = 60
    evaluation_periods = 1
    threshold = 0
    comparison_operator = "GreaterThanThreshold"
    treat_missing_data = "notBreaching"
    tags = local.tags 
}

resource "aws_cloudwatch_metric_alarm" "read_throttle" {
    alarm_name = "${local.name}-read-throughput-exceeded"
    namespace = "AWS/Kinesis"
    metric_name         = "ReadProvisionedThroughputExceeded"
    dimensions          = { StreamName = aws_kinesis_stream.this.name }
    statistic           = "Sum"
    period              = 60
    evaluation_periods  = 1
    threshold           = 0
    comparison_operator = "GreaterThanThreshold"
    treat_missing_data  = "notBreaching"
    tags                = local.tags
}