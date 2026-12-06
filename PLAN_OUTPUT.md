# Output de `tflocal plan`

```
============================================================================
  WARNING: 'tflocal' is deprecated. Use 'lstk terraform' instead.
============================================================================

  'tflocal' no longer receives updates.

  Get started with 'lstk', the new LocalStack CLI:
  https://docs.localstack.cloud/aws/developer-tools/running-localstack/lstk/

  Switch your scripts and CI workflows to 'lstk terraform':
  https://docs.localstack.cloud/aws/developer-tools/running-localstack/lstk/migration/#infrastructure-as-code

============================================================================

Continuing with 'tflocal'...


Warning: Deprecated Parameter

The parameter "dynamodb_table" is deprecated. Use parameter "use_lockfile"
instead.
module.identity.data.aws_iam_policy_document.processing_s3: Reading...
module.identity.data.aws_iam_policy_document.processing_assume: Reading...
module.network.data.aws_availability_zones.available: Reading...
module.network.data.aws_region.current: Reading...
data.aws_caller_identity.current: Reading...
module.network.data.aws_region.current: Read complete after 0s [id=us-east-1]
module.identity.data.aws_iam_policy_document.processing_assume: Read complete after 0s [id=3034459878]
module.identity.data.aws_iam_policy_document.processing_s3: Read complete after 0s [id=2936085809]
data.aws_caller_identity.current: Read complete after 0s [id=000000000000]
module.identity.data.aws_iam_policy_document.audit_assume: Reading...
module.identity.data.aws_iam_policy_document.audit_assume: Read complete after 0s [id=206882250]
module.network.data.aws_availability_zones.available: Read complete after 0s [id=us-east-1]

Terraform used the selected providers to generate the following execution
plan. Resource actions are indicated with the following symbols:
  + create

Terraform will perform the following actions:

  # module.identity.aws_iam_policy.processing_s3 will be created
  + resource "aws_iam_policy" "processing_s3" {
      + arn              = (known after apply)
      + attachment_count = (known after apply)
      + description      = "Acceso minimo a S3 (prefijo streaming/) para procesamiento de datos."
      + id               = (known after apply)
      + name             = "dataplatform-dev-data-processing-s3"
      + name_prefix      = (known after apply)
      + path             = "/"
      + policy           = jsonencode(
            {
              + Statement = [
                  + {
                      + Action    = "s3:ListBucket"
                      + Condition = {
                          + StringLike = {
                              + "s3:prefix" = [
                                  + "streaming",
                                  + "streaming/*",
                                ]
                            }
                        }
                      + Effect    = "Allow"
                      + Resource  = "arn:aws:s3:::mi-lakehouse-dev"
                      + Sid       = "ListBucketOnlyUnderPrefix"
                    },
                  + {
                      + Action   = [
                          + "s3:PutObject",
                          + "s3:GetObject",
                        ]
                      + Effect   = "Allow"
                      + Resource = "arn:aws:s3:::mi-lakehouse-dev/streaming/*"
                      + Sid      = "ReadWriteObjectsUnderPrefix"
                    },
                ]
              + Version   = "2012-10-17"
            }
        )
      + policy_id        = (known after apply)
      + tags             = {
          + "Environment" = "dev"
          + "ManagedBy"   = "terraform"
          + "Project"     = "dataplatform"
        }
      + tags_all         = {
          + "Environment" = "dev"
          + "ManagedBy"   = "terraform"
          + "Project"     = "dataplatform"
        }
    }

  # module.identity.aws_iam_role.audit will be created
  + resource "aws_iam_role" "audit" {
      + arn                   = (known after apply)
      + assume_role_policy    = jsonencode(
            {
              + Statement = [
                  + {
                      + Action    = "sts:AssumeRole"
                      + Condition = {
                          + Bool = {
                              + "aws:MultiFactorAuthPresent" = "true"
                            }
                        }
                      + Effect    = "Allow"
                      + Principal = {
                          + AWS = "arn:aws:iam::000000000000:root"
                        }
                      + Sid       = "AllowTrustedPrincipalsWithMFA"
                    },
                ]
              + Version   = "2012-10-17"
            }
        )
      + create_date           = (known after apply)
      + description           = "Rol de auditoría / control con acceso de solo lectura a S3."
      + force_detach_policies = false
      + id                    = (known after apply)
      + managed_policy_arns   = (known after apply)
      + max_session_duration  = 3600
      + name                  = "dataplatform-dev-data-audit-role"
      + name_prefix           = (known after apply)
      + path                  = "/"
      + tags                  = {
          + "Environment" = "dev"
          + "ManagedBy"   = "terraform"
          + "Project"     = "dataplatform"
        }
      + tags_all              = {
          + "Environment" = "dev"
          + "ManagedBy"   = "terraform"
          + "Project"     = "dataplatform"
        }
      + unique_id             = (known after apply)

      + inline_policy (known after apply)
    }

  # module.identity.aws_iam_role.processing will be created
  + resource "aws_iam_role" "processing" {
      + arn                   = (known after apply)
      + assume_role_policy    = jsonencode(
            {
              + Statement = [
                  + {
                      + Action    = "sts:AssumeRole"
                      + Effect    = "Allow"
                      + Principal = {
                          + Service = [
                              + "lambda.amazonaws.com",
                              + "kinesisanalytics.amazonaws.com",
                            ]
                        }
                      + Sid       = "AllowServiceAssume"
                    },
                ]
              + Version   = "2012-10-17"
            }
        )
      + create_date           = (known after apply)
      + description           = "Rol de ejecucion para Lambda/Flink con acceso acotado a un prefijo de S3."
      + force_detach_policies = false
      + id                    = (known after apply)
      + managed_policy_arns   = (known after apply)
      + max_session_duration  = 3600
      + name                  = "dataplatform-dev-data-processing-role"
      + name_prefix           = (known after apply)
      + path                  = "/"
      + tags                  = {
          + "Environment" = "dev"
          + "ManagedBy"   = "terraform"
          + "Project"     = "dataplatform"
        }
      + tags_all              = {
          + "Environment" = "dev"
          + "ManagedBy"   = "terraform"
          + "Project"     = "dataplatform"
        }
      + unique_id             = (known after apply)

      + inline_policy (known after apply)
    }

  # module.identity.aws_iam_role_policy_attachment.audit_security_audit will be created
  + resource "aws_iam_role_policy_attachment" "audit_security_audit" {
      + id         = (known after apply)
      + policy_arn = "arn:aws:iam::aws:policy/SecurityAudit"
      + role       = "dataplatform-dev-data-audit-role"
    }

  # module.identity.aws_iam_role_policy_attachment.audit_view_only will be created
  + resource "aws_iam_role_policy_attachment" "audit_view_only" {
      + id         = (known after apply)
      + policy_arn = "arn:aws:iam::aws:policy/job-function/ViewOnlyAccess"
      + role       = "dataplatform-dev-data-audit-role"
    }

  # module.identity.aws_iam_role_policy_attachment.processing_s3 will be created
  + resource "aws_iam_role_policy_attachment" "processing_s3" {
      + id         = (known after apply)
      + policy_arn = (known after apply)
      + role       = "dataplatform-dev-data-processing-role"
    }

  # module.network.aws_default_security_group.default will be created
  + resource "aws_default_security_group" "default" {
      + arn                    = (known after apply)
      + description            = (known after apply)
      + egress                 = (known after apply)
      + id                     = (known after apply)
      + ingress                = (known after apply)
      + name                   = (known after apply)
      + name_prefix            = (known after apply)
      + owner_id               = (known after apply)
      + revoke_rules_on_delete = false
      + tags                   = {
          + "Environment" = "dev"
          + "ManagedBy"   = "terraform"
          + "Name"        = "dataplatform-dev-default-sg"
          + "Project"     = "dataplatform"
        }
      + tags_all               = {
          + "Environment" = "dev"
          + "ManagedBy"   = "terraform"
          + "Name"        = "dataplatform-dev-default-sg"
          + "Project"     = "dataplatform"
        }
      + vpc_id                 = (known after apply)
    }

  # module.network.aws_route_table.private[0] will be created
  + resource "aws_route_table" "private" {
      + arn              = (known after apply)
      + id               = (known after apply)
      + owner_id         = (known after apply)
      + propagating_vgws = (known after apply)
      + route            = (known after apply)
      + tags             = {
          + "Environment" = "dev"
          + "ManagedBy"   = "terraform"
          + "Name"        = "dataplatform-dev-private-rt-us-east-1a"
          + "Project"     = "dataplatform"
        }
      + tags_all         = {
          + "Environment" = "dev"
          + "ManagedBy"   = "terraform"
          + "Name"        = "dataplatform-dev-private-rt-us-east-1a"
          + "Project"     = "dataplatform"
        }
      + vpc_id           = (known after apply)
    }

  # module.network.aws_route_table.private[1] will be created
  + resource "aws_route_table" "private" {
      + arn              = (known after apply)
      + id               = (known after apply)
      + owner_id         = (known after apply)
      + propagating_vgws = (known after apply)
      + route            = (known after apply)
      + tags             = {
          + "Environment" = "dev"
          + "ManagedBy"   = "terraform"
          + "Name"        = "dataplatform-dev-private-rt-us-east-1b"
          + "Project"     = "dataplatform"
        }
      + tags_all         = {
          + "Environment" = "dev"
          + "ManagedBy"   = "terraform"
          + "Name"        = "dataplatform-dev-private-rt-us-east-1b"
          + "Project"     = "dataplatform"
        }
      + vpc_id           = (known after apply)
    }

  # module.network.aws_route_table_association.private[0] will be created
  + resource "aws_route_table_association" "private" {
      + id             = (known after apply)
      + route_table_id = (known after apply)
      + subnet_id      = (known after apply)
    }

  # module.network.aws_route_table_association.private[1] will be created
  + resource "aws_route_table_association" "private" {
      + id             = (known after apply)
      + route_table_id = (known after apply)
      + subnet_id      = (known after apply)
    }

  # module.network.aws_subnet.private[0] will be created
  + resource "aws_subnet" "private" {
      + arn                                            = (known after apply)
      + assign_ipv6_address_on_creation                = false
      + availability_zone                              = "us-east-1a"
      + availability_zone_id                           = (known after apply)
      + cidr_block                                     = "10.10.0.0/20"
      + enable_dns64                                   = false
      + enable_resource_name_dns_a_record_on_launch    = false
      + enable_resource_name_dns_aaaa_record_on_launch = false
      + id                                             = (known after apply)
      + ipv6_cidr_block_association_id                 = (known after apply)
      + ipv6_native                                    = false
      + map_public_ip_on_launch                        = false
      + owner_id                                       = (known after apply)
      + private_dns_hostname_type_on_launch            = (known after apply)
      + tags                                           = {
          + "Environment" = "dev"
          + "ManagedBy"   = "terraform"
          + "Name"        = "dataplatform-dev-private-us-east-1a"
          + "Project"     = "dataplatform"
          + "Tier"        = "private"
        }
      + tags_all                                       = {
          + "Environment" = "dev"
          + "ManagedBy"   = "terraform"
          + "Name"        = "dataplatform-dev-private-us-east-1a"
          + "Project"     = "dataplatform"
          + "Tier"        = "private"
        }
      + vpc_id                                         = (known after apply)
    }

  # module.network.aws_subnet.private[1] will be created
  + resource "aws_subnet" "private" {
      + arn                                            = (known after apply)
      + assign_ipv6_address_on_creation                = false
      + availability_zone                              = "us-east-1b"
      + availability_zone_id                           = (known after apply)
      + cidr_block                                     = "10.10.16.0/20"
      + enable_dns64                                   = false
      + enable_resource_name_dns_a_record_on_launch    = false
      + enable_resource_name_dns_aaaa_record_on_launch = false
      + id                                             = (known after apply)
      + ipv6_cidr_block_association_id                 = (known after apply)
      + ipv6_native                                    = false
      + map_public_ip_on_launch                        = false
      + owner_id                                       = (known after apply)
      + private_dns_hostname_type_on_launch            = (known after apply)
      + tags                                           = {
          + "Environment" = "dev"
          + "ManagedBy"   = "terraform"
          + "Name"        = "dataplatform-dev-private-us-east-1b"
          + "Project"     = "dataplatform"
          + "Tier"        = "private"
        }
      + tags_all                                       = {
          + "Environment" = "dev"
          + "ManagedBy"   = "terraform"
          + "Name"        = "dataplatform-dev-private-us-east-1b"
          + "Project"     = "dataplatform"
          + "Tier"        = "private"
        }
      + vpc_id                                         = (known after apply)
    }

  # module.network.aws_vpc.this will be created
  + resource "aws_vpc" "this" {
      + arn                                  = (known after apply)
      + cidr_block                           = "10.10.0.0/16"
      + default_network_acl_id               = (known after apply)
      + default_route_table_id               = (known after apply)
      + default_security_group_id            = (known after apply)
      + dhcp_options_id                      = (known after apply)
      + enable_dns_hostnames                 = true
      + enable_dns_support                   = true
      + enable_network_address_usage_metrics = (known after apply)
      + id                                   = (known after apply)
      + instance_tenancy                     = "default"
      + ipv6_association_id                  = (known after apply)
      + ipv6_cidr_block                      = (known after apply)
      + ipv6_cidr_block_network_border_group = (known after apply)
      + main_route_table_id                  = (known after apply)
      + owner_id                             = (known after apply)
      + tags                                 = {
          + "Environment" = "dev"
          + "ManagedBy"   = "terraform"
          + "Name"        = "dataplatform-dev-vpc"
          + "Project"     = "dataplatform"
        }
      + tags_all                             = {
          + "Environment" = "dev"
          + "ManagedBy"   = "terraform"
          + "Name"        = "dataplatform-dev-vpc"
          + "Project"     = "dataplatform"
        }
    }

  # module.network.aws_vpc_endpoint.s3 will be created
  + resource "aws_vpc_endpoint" "s3" {
      + arn                   = (known after apply)
      + cidr_blocks           = (known after apply)
      + dns_entry             = (known after apply)
      + id                    = (known after apply)
      + ip_address_type       = (known after apply)
      + network_interface_ids = (known after apply)
      + owner_id              = (known after apply)
      + policy                = (known after apply)
      + prefix_list_id        = (known after apply)
      + private_dns_enabled   = (known after apply)
      + requester_managed     = (known after apply)
      + route_table_ids       = (known after apply)
      + security_group_ids    = (known after apply)
      + service_name          = "com.amazonaws.us-east-1.s3"
      + service_region        = (known after apply)
      + state                 = (known after apply)
      + subnet_ids            = (known after apply)
      + tags                  = {
          + "Environment" = "dev"
          + "ManagedBy"   = "terraform"
          + "Name"        = "dataplatform-dev-s3-endpoint"
          + "Project"     = "dataplatform"
        }
      + tags_all              = {
          + "Environment" = "dev"
          + "ManagedBy"   = "terraform"
          + "Name"        = "dataplatform-dev-s3-endpoint"
          + "Project"     = "dataplatform"
        }
      + vpc_endpoint_type     = "Gateway"
      + vpc_id                = (known after apply)

      + dns_options (known after apply)

      + subnet_configuration (known after apply)
    }

Plan: 15 to add, 0 to change, 0 to destroy.

Changes to Outputs:
  + audit_role_arn           = (known after apply)
  + data_processing_role_arn = (known after apply)
  + private_subnet_ids       = [
      + (known after apply),
      + (known after apply),
    ]
  + s3_gateway_endpoint_id   = (known after apply)
  + vpc_id                   = (known after apply)

─────────────────────────────────────────────────────────────────────────────

Note: You didn't use the -out option to save this plan, so Terraform can't
guarantee to take exactly these actions if you run "terraform apply" now.


```

## Resultado
# Output de `tflocal apply`
```
============================================================================
  WARNING: 'tflocal' is deprecated. Use 'lstk terraform' instead.
============================================================================

  'tflocal' no longer receives updates.

  Get started with 'lstk', the new LocalStack CLI:
  https://docs.localstack.cloud/aws/developer-tools/running-localstack/lstk/

  Switch your scripts and CI workflows to 'lstk terraform':
  https://docs.localstack.cloud/aws/developer-tools/running-localstack/lstk/migration/#infrastructure-as-code

============================================================================

Continuing with 'tflocal'...


Warning: Deprecated Parameter

The parameter "dynamodb_table" is deprecated. Use parameter "use_lockfile"
instead.
module.network.data.aws_availability_zones.available: Reading...
module.identity.data.aws_iam_policy_document.processing_assume: Reading...
module.identity.data.aws_iam_policy_document.processing_s3: Reading...
data.aws_caller_identity.current: Reading...
module.network.data.aws_region.current: Reading...
module.identity.data.aws_iam_policy_document.processing_assume: Read complete after 0s [id=3034459878]
module.identity.data.aws_iam_policy_document.processing_s3: Read complete after 0s [id=2936085809]
module.network.data.aws_region.current: Read complete after 0s [id=us-east-1]
data.aws_caller_identity.current: Read complete after 0s [id=000000000000]
module.identity.data.aws_iam_policy_document.audit_assume: Reading...
module.identity.data.aws_iam_policy_document.audit_assume: Read complete after 0s [id=206882250]
module.network.data.aws_availability_zones.available: Read complete after 0s [id=us-east-1]

Terraform used the selected providers to generate the following execution
plan. Resource actions are indicated with the following symbols:
  + create

Terraform will perform the following actions:

  # module.identity.aws_iam_policy.processing_s3 will be created
  + resource "aws_iam_policy" "processing_s3" {
      + arn              = (known after apply)
      + attachment_count = (known after apply)
      + description      = "Acceso minimo a S3 (prefijo streaming/) para procesamiento de datos."
      + id               = (known after apply)
      + name             = "dataplatform-dev-data-processing-s3"
      + name_prefix      = (known after apply)
      + path             = "/"
      + policy           = jsonencode(
            {
              + Statement = [
                  + {
                      + Action    = "s3:ListBucket"
                      + Condition = {
                          + StringLike = {
                              + "s3:prefix" = [
                                  + "streaming",
                                  + "streaming/*",
                                ]
                            }
                        }
                      + Effect    = "Allow"
                      + Resource  = "arn:aws:s3:::mi-lakehouse-dev"
                      + Sid       = "ListBucketOnlyUnderPrefix"
                    },
                  + {
                      + Action   = [
                          + "s3:PutObject",
                          + "s3:GetObject",
                        ]
                      + Effect   = "Allow"
                      + Resource = "arn:aws:s3:::mi-lakehouse-dev/streaming/*"
                      + Sid      = "ReadWriteObjectsUnderPrefix"
                    },
                ]
              + Version   = "2012-10-17"
            }
        )
      + policy_id        = (known after apply)
      + tags             = {
          + "Environment" = "dev"
          + "ManagedBy"   = "terraform"
          + "Project"     = "dataplatform"
        }
      + tags_all         = {
          + "Environment" = "dev"
          + "ManagedBy"   = "terraform"
          + "Project"     = "dataplatform"
        }
    }

  # module.identity.aws_iam_role.audit will be created
  + resource "aws_iam_role" "audit" {
      + arn                   = (known after apply)
      + assume_role_policy    = jsonencode(
            {
              + Statement = [
                  + {
                      + Action    = "sts:AssumeRole"
                      + Condition = {
                          + Bool = {
                              + "aws:MultiFactorAuthPresent" = "true"
                            }
                        }
                      + Effect    = "Allow"
                      + Principal = {
                          + AWS = "arn:aws:iam::000000000000:root"
                        }
                      + Sid       = "AllowTrustedPrincipalsWithMFA"
                    },
                ]
              + Version   = "2012-10-17"
            }
        )
      + create_date           = (known after apply)
      + description           = "Rol de auditoría / control con acceso de solo lectura a S3."
      + force_detach_policies = false
      + id                    = (known after apply)
      + managed_policy_arns   = (known after apply)
      + max_session_duration  = 3600
      + name                  = "dataplatform-dev-data-audit-role"
      + name_prefix           = (known after apply)
      + path                  = "/"
      + tags                  = {
          + "Environment" = "dev"
          + "ManagedBy"   = "terraform"
          + "Project"     = "dataplatform"
        }
      + tags_all              = {
          + "Environment" = "dev"
          + "ManagedBy"   = "terraform"
          + "Project"     = "dataplatform"
        }
      + unique_id             = (known after apply)

      + inline_policy (known after apply)
    }

  # module.identity.aws_iam_role.processing will be created
  + resource "aws_iam_role" "processing" {
      + arn                   = (known after apply)
      + assume_role_policy    = jsonencode(
            {
              + Statement = [
                  + {
                      + Action    = "sts:AssumeRole"
                      + Effect    = "Allow"
                      + Principal = {
                          + Service = [
                              + "lambda.amazonaws.com",
                              + "kinesisanalytics.amazonaws.com",
                            ]
                        }
                      + Sid       = "AllowServiceAssume"
                    },
                ]
              + Version   = "2012-10-17"
            }
        )
      + create_date           = (known after apply)
      + description           = "Rol de ejecucion para Lambda/Flink con acceso acotado a un prefijo de S3."
      + force_detach_policies = false
      + id                    = (known after apply)
      + managed_policy_arns   = (known after apply)
      + max_session_duration  = 3600
      + name                  = "dataplatform-dev-data-processing-role"
      + name_prefix           = (known after apply)
      + path                  = "/"
      + tags                  = {
          + "Environment" = "dev"
          + "ManagedBy"   = "terraform"
          + "Project"     = "dataplatform"
        }
      + tags_all              = {
          + "Environment" = "dev"
          + "ManagedBy"   = "terraform"
          + "Project"     = "dataplatform"
        }
      + unique_id             = (known after apply)

      + inline_policy (known after apply)
    }

  # module.identity.aws_iam_role_policy_attachment.audit_security_audit will be created
  + resource "aws_iam_role_policy_attachment" "audit_security_audit" {
      + id         = (known after apply)
      + policy_arn = "arn:aws:iam::aws:policy/SecurityAudit"
      + role       = "dataplatform-dev-data-audit-role"
    }

  # module.identity.aws_iam_role_policy_attachment.audit_view_only will be created
  + resource "aws_iam_role_policy_attachment" "audit_view_only" {
      + id         = (known after apply)
      + policy_arn = "arn:aws:iam::aws:policy/job-function/ViewOnlyAccess"
      + role       = "dataplatform-dev-data-audit-role"
    }

  # module.identity.aws_iam_role_policy_attachment.processing_s3 will be created
  + resource "aws_iam_role_policy_attachment" "processing_s3" {
      + id         = (known after apply)
      + policy_arn = (known after apply)
      + role       = "dataplatform-dev-data-processing-role"
    }

  # module.network.aws_default_security_group.default will be created
  + resource "aws_default_security_group" "default" {
      + arn                    = (known after apply)
      + description            = (known after apply)
      + egress                 = (known after apply)
      + id                     = (known after apply)
      + ingress                = (known after apply)
      + name                   = (known after apply)
      + name_prefix            = (known after apply)
      + owner_id               = (known after apply)
      + revoke_rules_on_delete = false
      + tags                   = {
          + "Environment" = "dev"
          + "ManagedBy"   = "terraform"
          + "Name"        = "dataplatform-dev-default-sg"
          + "Project"     = "dataplatform"
        }
      + tags_all               = {
          + "Environment" = "dev"
          + "ManagedBy"   = "terraform"
          + "Name"        = "dataplatform-dev-default-sg"
          + "Project"     = "dataplatform"
        }
      + vpc_id                 = (known after apply)
    }

  # module.network.aws_route_table.private[0] will be created
  + resource "aws_route_table" "private" {
      + arn              = (known after apply)
      + id               = (known after apply)
      + owner_id         = (known after apply)
      + propagating_vgws = (known after apply)
      + route            = (known after apply)
      + tags             = {
          + "Environment" = "dev"
          + "ManagedBy"   = "terraform"
          + "Name"        = "dataplatform-dev-private-rt-us-east-1a"
          + "Project"     = "dataplatform"
        }
      + tags_all         = {
          + "Environment" = "dev"
          + "ManagedBy"   = "terraform"
          + "Name"        = "dataplatform-dev-private-rt-us-east-1a"
          + "Project"     = "dataplatform"
        }
      + vpc_id           = (known after apply)
    }

  # module.network.aws_route_table.private[1] will be created
  + resource "aws_route_table" "private" {
      + arn              = (known after apply)
      + id               = (known after apply)
      + owner_id         = (known after apply)
      + propagating_vgws = (known after apply)
      + route            = (known after apply)
      + tags             = {
          + "Environment" = "dev"
          + "ManagedBy"   = "terraform"
          + "Name"        = "dataplatform-dev-private-rt-us-east-1b"
          + "Project"     = "dataplatform"
        }
      + tags_all         = {
          + "Environment" = "dev"
          + "ManagedBy"   = "terraform"
          + "Name"        = "dataplatform-dev-private-rt-us-east-1b"
          + "Project"     = "dataplatform"
        }
      + vpc_id           = (known after apply)
    }

  # module.network.aws_route_table_association.private[0] will be created
  + resource "aws_route_table_association" "private" {
      + id             = (known after apply)
      + route_table_id = (known after apply)
      + subnet_id      = (known after apply)
    }

  # module.network.aws_route_table_association.private[1] will be created
  + resource "aws_route_table_association" "private" {
      + id             = (known after apply)
      + route_table_id = (known after apply)
      + subnet_id      = (known after apply)
    }

  # module.network.aws_subnet.private[0] will be created
  + resource "aws_subnet" "private" {
      + arn                                            = (known after apply)
      + assign_ipv6_address_on_creation                = false
      + availability_zone                              = "us-east-1a"
      + availability_zone_id                           = (known after apply)
      + cidr_block                                     = "10.10.0.0/20"
      + enable_dns64                                   = false
      + enable_resource_name_dns_a_record_on_launch    = false
      + enable_resource_name_dns_aaaa_record_on_launch = false
      + id                                             = (known after apply)
      + ipv6_cidr_block_association_id                 = (known after apply)
      + ipv6_native                                    = false
      + map_public_ip_on_launch                        = false
      + owner_id                                       = (known after apply)
      + private_dns_hostname_type_on_launch            = (known after apply)
      + tags                                           = {
          + "Environment" = "dev"
          + "ManagedBy"   = "terraform"
          + "Name"        = "dataplatform-dev-private-us-east-1a"
          + "Project"     = "dataplatform"
          + "Tier"        = "private"
        }
      + tags_all                                       = {
          + "Environment" = "dev"
          + "ManagedBy"   = "terraform"
          + "Name"        = "dataplatform-dev-private-us-east-1a"
          + "Project"     = "dataplatform"
          + "Tier"        = "private"
        }
      + vpc_id                                         = (known after apply)
    }

  # module.network.aws_subnet.private[1] will be created
  + resource "aws_subnet" "private" {
      + arn                                            = (known after apply)
      + assign_ipv6_address_on_creation                = false
      + availability_zone                              = "us-east-1b"
      + availability_zone_id                           = (known after apply)
      + cidr_block                                     = "10.10.16.0/20"
      + enable_dns64                                   = false
      + enable_resource_name_dns_a_record_on_launch    = false
      + enable_resource_name_dns_aaaa_record_on_launch = false
      + id                                             = (known after apply)
      + ipv6_cidr_block_association_id                 = (known after apply)
      + ipv6_native                                    = false
      + map_public_ip_on_launch                        = false
      + owner_id                                       = (known after apply)
      + private_dns_hostname_type_on_launch            = (known after apply)
      + tags                                           = {
          + "Environment" = "dev"
          + "ManagedBy"   = "terraform"
          + "Name"        = "dataplatform-dev-private-us-east-1b"
          + "Project"     = "dataplatform"
          + "Tier"        = "private"
        }
      + tags_all                                       = {
          + "Environment" = "dev"
          + "ManagedBy"   = "terraform"
          + "Name"        = "dataplatform-dev-private-us-east-1b"
          + "Project"     = "dataplatform"
          + "Tier"        = "private"
        }
      + vpc_id                                         = (known after apply)
    }

  # module.network.aws_vpc.this will be created
  + resource "aws_vpc" "this" {
      + arn                                  = (known after apply)
      + cidr_block                           = "10.10.0.0/16"
      + default_network_acl_id               = (known after apply)
      + default_route_table_id               = (known after apply)
      + default_security_group_id            = (known after apply)
      + dhcp_options_id                      = (known after apply)
      + enable_dns_hostnames                 = true
      + enable_dns_support                   = true
      + enable_network_address_usage_metrics = (known after apply)
      + id                                   = (known after apply)
      + instance_tenancy                     = "default"
      + ipv6_association_id                  = (known after apply)
      + ipv6_cidr_block                      = (known after apply)
      + ipv6_cidr_block_network_border_group = (known after apply)
      + main_route_table_id                  = (known after apply)
      + owner_id                             = (known after apply)
      + tags                                 = {
          + "Environment" = "dev"
          + "ManagedBy"   = "terraform"
          + "Name"        = "dataplatform-dev-vpc"
          + "Project"     = "dataplatform"
        }
      + tags_all                             = {
          + "Environment" = "dev"
          + "ManagedBy"   = "terraform"
          + "Name"        = "dataplatform-dev-vpc"
          + "Project"     = "dataplatform"
        }
    }

  # module.network.aws_vpc_endpoint.s3 will be created
  + resource "aws_vpc_endpoint" "s3" {
      + arn                   = (known after apply)
      + cidr_blocks           = (known after apply)
      + dns_entry             = (known after apply)
      + id                    = (known after apply)
      + ip_address_type       = (known after apply)
      + network_interface_ids = (known after apply)
      + owner_id              = (known after apply)
      + policy                = (known after apply)
      + prefix_list_id        = (known after apply)
      + private_dns_enabled   = (known after apply)
      + requester_managed     = (known after apply)
      + route_table_ids       = (known after apply)
      + security_group_ids    = (known after apply)
      + service_name          = "com.amazonaws.us-east-1.s3"
      + service_region        = (known after apply)
      + state                 = (known after apply)
      + subnet_ids            = (known after apply)
      + tags                  = {
          + "Environment" = "dev"
          + "ManagedBy"   = "terraform"
          + "Name"        = "dataplatform-dev-s3-endpoint"
          + "Project"     = "dataplatform"
        }
      + tags_all              = {
          + "Environment" = "dev"
          + "ManagedBy"   = "terraform"
          + "Name"        = "dataplatform-dev-s3-endpoint"
          + "Project"     = "dataplatform"
        }
      + vpc_endpoint_type     = "Gateway"
      + vpc_id                = (known after apply)

      + dns_options (known after apply)

      + subnet_configuration (known after apply)
    }

Plan: 15 to add, 0 to change, 0 to destroy.

Changes to Outputs:
  + audit_role_arn           = (known after apply)
  + data_processing_role_arn = (known after apply)
  + private_subnet_ids       = [
      + (known after apply),
      + (known after apply),
    ]
  + s3_gateway_endpoint_id   = (known after apply)
  + vpc_id                   = (known after apply)
module.network.aws_vpc.this: Creating...
module.identity.aws_iam_policy.processing_s3: Creating...
module.identity.aws_iam_role.audit: Creating...
module.identity.aws_iam_role.processing: Creating...
module.identity.aws_iam_policy.processing_s3: Creation complete after 0s [id=arn:aws:iam::000000000000:policy/dataplatform-dev-data-processing-s3]
module.identity.aws_iam_role.processing: Creation complete after 0s [id=dataplatform-dev-data-processing-role]
module.identity.aws_iam_role_policy_attachment.processing_s3: Creating...
module.identity.aws_iam_role.audit: Creation complete after 0s [id=dataplatform-dev-data-audit-role]
module.identity.aws_iam_role_policy_attachment.audit_view_only: Creating...
module.identity.aws_iam_role_policy_attachment.audit_security_audit: Creating...
module.identity.aws_iam_role_policy_attachment.audit_security_audit: Creation complete after 0s [id=dataplatform-dev-data-audit-role-20261206130758905600000003]
module.identity.aws_iam_role_policy_attachment.processing_s3: Creation complete after 0s [id=dataplatform-dev-data-processing-role-20261206130758904900000002]
module.identity.aws_iam_role_policy_attachment.audit_view_only: Creation complete after 0s [id=dataplatform-dev-data-audit-role-20261206130758904900000001]
module.network.aws_vpc.this: Still creating... [00m10s elapsed]
module.network.aws_vpc.this: Creation complete after 10s [id=vpc-b4d06a25c8655e771]
module.network.aws_route_table.private[1]: Creating...
module.network.aws_route_table.private[0]: Creating...
module.network.aws_subnet.private[0]: Creating...
module.network.aws_subnet.private[1]: Creating...
module.network.aws_default_security_group.default: Creating...
module.network.aws_subnet.private[1]: Creation complete after 1s [id=subnet-a62d14d509d35a28c]
module.network.aws_subnet.private[0]: Creation complete after 1s [id=subnet-f30f94e99cb55b58f]
module.network.aws_route_table.private[1]: Creation complete after 1s [id=rtb-cc4462e0e24950287]
module.network.aws_route_table.private[0]: Creation complete after 1s [id=rtb-c91eb895c6dafb541]
module.network.aws_route_table_association.private[0]: Creating...
module.network.aws_route_table_association.private[1]: Creating...
module.network.aws_vpc_endpoint.s3: Creating...
module.network.aws_default_security_group.default: Creation complete after 1s [id=sg-a7b2ddacb66234ef4]
module.network.aws_route_table_association.private[1]: Creation complete after 0s [id=rtbassoc-2c87e95f3f96381a9]
module.network.aws_route_table_association.private[0]: Creation complete after 0s [id=rtbassoc-875754bbaa066fa17]
module.network.aws_vpc_endpoint.s3: Creation complete after 5s [id=vpce-c4b2219075694b364]

Apply complete! Resources: 15 added, 0 changed, 0 destroyed.

Outputs:

audit_role_arn = "arn:aws:iam::000000000000:role/dataplatform-dev-data-audit-role"
data_processing_role_arn = "arn:aws:iam::000000000000:role/dataplatform-dev-data-processing-role"
private_subnet_ids = [
  "subnet-f30f94e99cb55b58f",
  "subnet-a62d14d509d35a28c",
]
s3_gateway_endpoint_id = "vpce-c4b2219075694b364"
vpc_id = "vpc-b4d06a25c8655e771"


```



# Output de `endpoints`

```
{
    "VpcEndpoints": [
        {
            "VpcEndpointId": "vpce-c4b2219075694b364",
            "VpcEndpointType": "Gateway",
            "VpcId": "vpc-b4d06a25c8655e771",
            "ServiceName": "com.amazonaws.us-east-1.s3",
            "State": "available",
            "PolicyDocument": "{\"Statement\": [{\"Effect\": \"Allow\", \"Principal\": \"*\", \"Action\": \"*\", \"Resource\": \"*\"}]}",
            "RouteTableIds": [
                "rtb-c91eb895c6dafb541",
                "rtb-cc4462e0e24950287"
            ],
            "SubnetIds": [],
            "Groups": [],
            "IpAddressType": "ipv4",
            "DnsOptions": {
                "DnsRecordIpType": "ipv4"
            },
            "PrivateDnsEnabled": false,
            "RequesterManaged": false,
            "NetworkInterfaceIds": [],
            "DnsEntries": [],
            "CreationTimestamp": "2026-12-06T13:08:09+00:00",
            "Tags": [
                {
                    "Key": "Project",
                    "Value": "dataplatform"
                },
                {
                    "Key": "Name",
                    "Value": "dataplatform-dev-s3-endpoint"
                },
                {
                    "Key": "Environment",
                    "Value": "dev"
                },
                {
                    "Key": "ManagedBy",
                    "Value": "terraform"
                }
            ],
            "OwnerId": "000000000000"
        }
    ]
}


```
