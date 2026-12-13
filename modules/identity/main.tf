locals {
  name_prefix = "${var.project}-${var.environment}"
  bucket_arn  = "arn:aws:s3:::${var.data_bucket_name}"
  prefix      = trimsuffix(var.data_prefix, "/")
  common_tags = merge(var.tags, {
    Environment = var.environment
    Project     = var.project
    ManagedBy   = "terraform"
  })
}

## Rol de ejecucion: procesamiento de datos (Lambda / Flink) ## 
data "aws_iam_policy_document" "processing_assume" {
  statement {
    sid     = "AllowServiceAssume"
    effect  = "Allow"
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = var.processing_service_principals
    }
  }
}

resource "aws_iam_role" "processing" {
  name               = "${local.name_prefix}-data-processing-role"
  description        = "Rol de ejecucion para Lambda/Flink con acceso acotado a un prefijo de S3."
  assume_role_policy = data.aws_iam_policy_document.processing_assume.json
  tags               = local.common_tags
}

# Solo ListBucket / GetObject / PutObject sobre un prefijo especifico.
data "aws_iam_policy_document" "processing_s3" {
  statement {
    sid       = "ListBucketOnlyUnderPrefix"
    effect    = "Allow"
    actions   = ["s3:ListBucket"]
    resources = [local.bucket_arn]
    condition {
      test     = "StringLike"
      variable = "s3:prefix"
      values   = ["${local.prefix}", "${local.prefix}/*"]
    }
  }

  statement {
    sid       = "ReadWriteObjectsUnderPrefix"
    effect    = "Allow"
    actions   = ["s3:GetObject", "s3:PutObject"]
    resources = ["${local.bucket_arn}/${local.prefix}/*"]
  }
}

resource "aws_iam_policy" "processing_s3" {
  name        = "${local.name_prefix}-data-processing-s3"
  description = "Acceso minimo a S3 (prefijo ${local.prefix}/) para procesamiento de datos."
  policy      = data.aws_iam_policy_document.processing_s3.json
  tags        = local.common_tags
}

resource "aws_iam_role_policy_attachment" "processing_s3" {
  role       = aws_iam_role.processing.name
  policy_arn = aws_iam_policy.processing_s3.arn
}

##Rol del plano de control: solo lectura / auditoría##
data "aws_iam_policy_document" "audit_assume" {
  statement {
    sid     = "AllowTrustedPrincipalsWithMFA"
    effect  = "Allow"
    actions = ["sts:AssumeRole"]
    principals {
      type        = "AWS"
      identifiers = var.audit_trusted_principal_arns
    }
    condition {
      test     = "Bool"
      variable = "aws:MultiFactorAuthPresent"
      values   = ["true"]
    }
  }
}

resource "aws_iam_role" "audit" {
  name               = "${local.name_prefix}-data-audit-role"
  description        = "Rol de auditoría / control con acceso de solo lectura a S3."
  assume_role_policy = data.aws_iam_policy_document.audit_assume.json
  tags               = local.common_tags
}

data "aws_iam_policy_document" "audit_scoped" {
  #1-Lectura acotada a s3 (Data Lake y Estado de Terraform)
  statement {
    sid = "S3AuditRead"
    actions = [
      "s3:GetBucketLocation",
      "s3:GetBucketAcl",
      "s3:GetBucketLogging",
      "s3:GetBucketVersioning",
      "s3:GetEncryptionConfiguration",
      "s3:ListBucket"
    ]
    resources = [
      local.bucket_arn
    ]
  } 
  # 2-Lectura de meatadatos de Red/VPC y Dynamo Lock 
  statement {
    sid = "InfraAuditRead"
    actions = [
      "ec2:DescribeVpcs",
      "ec2:DescribeSubnets",
      "ec2:DescribeSecurityGroups",
      "ec2:DescribeRouteTables",
      "ec2:DescribeTable"
    ]
    # Algunas de acciones de describe en EC2 requieren "*" a nivel de recurso porl imitacion de AWS
    resources = ["*"]
  }
  #3. Lectura de logs y metricas
  statement {
    sid = "ObservabilityAuditRead"
    actions = [
      "logs:DescribeLogGroups",
      "logs:DescribeLogStreams",
      "cloudwatch:DescribeAlarms",
    ]
    resources = ["*"]
  }
}

resource "aws_iam_policy" "audit_scoped" {
  name        = "${local.name_prefix}-data-audit-scoped"
  description = "Politica de auditoria de solo lectura acotada al stack de datos "
  policy      = data.aws_iam_policy_document.audit_scoped.json
  tags        = local.common_tags
}

resource "aws_iam_role_policy_attachment" "audit_attach" {
  role       = aws_iam_role.audit.name
  policy_arn = aws_iam_policy.audit_scoped.arn
}