# Infraestructura base de datos – Terraform (Pre-entrega 1)

Andamiaje de la plataforma de datos: backend remoto, red privada optimizada para S3 e identidades IAM mínimas.

## Estructura

```
.
├── bootstrap/            # Crea bucket S3 + tabla DynamoDB del backend (se ejecuta una vez)
├── modules/
│   ├── network/          # VPC, subredes privadas, route tables, S3 Gateway Endpoint
│   └── identity/         # Rol de procesamiento (Lambda/Flink) y rol de auditoría
├── environments/
│   └── dev/              # Llama a los módulos y configura el backend
├── PLAN_OUTPUT.md
└── .gitignore
```

## Recursos que se crean

| Componente | Recursos |
|---|---|
| Bootstrap | S3 (versionado, SSE AES256, bloqueo público, solo HTTPS), DynamoDB `LockID` (PAY_PER_REQUEST) |
| Network | VPC, 2 subredes privadas en AZ distintas, 1 route table por subred, S3 Gateway Endpoint asociado a todas, default SG sin reglas |
| Identity | Rol `data-processing` (Lambda / Managed Flink) con `s3:ListBucket`, `s3:GetObject`, `s3:PutObject` solo sobre un prefijo; rol `control-plane-audit` de solo lectura (SecurityAudit + ViewOnlyAccess, requiere MFA) |

**Seguridad de red:** no hay Internet Gateway, NAT ni IPs públicas. El acceso a S3 va por el Gateway Endpoint.

## Requisitos

- Terraform >= 1.5, AWS CLI con credenciales válidas
- (Opcional) `tflint`

## Despliegue paso a paso

### 1. Bootstrap del backend (una sola vez)

```bash
cd bootstrap
terraform init
terraform apply
# Anotar outputs: state_bucket_name y lock_table_name
```

### 2. Configurar el entorno dev

```bash
cd ../environments/dev
cp backend.hcl.example backend.hcl            # completar bucket/tabla
cp terraform.tfvars.example terraform.tfvars  # completar data_bucket_name
terraform init -backend-config=backend.hcl
```

### 3. Validar, planificar y aplicar

```bash
terraform fmt -recursive ../..
terraform validate
tflint            # opcional
terraform plan -out=tfplan
terraform apply tfplan
```

Guardar el output del plan en `PLAN_OUTPUT.md`.

## Outputs (inputs de la próxima pre-entrega)

`vpc_id`, `private_subnet_ids`, `s3_gateway_endpoint_id`, `data_processing_role_arn`, `audit_role_arn`.

Desde otro stack: `terraform_remote_state` apuntando a `dev/base-infra/terraform.tfstate`.

## Reutilización en otros entornos

Crear `environments/prod/` copiando `dev/`, cambiando `key` del backend (`prod/base-infra/...`) y los valores de `environment`, `vpc_cidr` y bucket. Los módulos no se modifican.

## Extender el rol para Flink (módulos 2 y 3)

Adjuntar una política adicional al rol usando el output `data_processing_role_name`, por ejemplo con `kinesis:DescribeStream`, `kinesis:GetShardIterator`, `kinesis:GetRecords`, `kinesis:ListShards` sobre el ARN concreto del stream (nunca `*`).

## Buenas prácticas aplicadas

- Sin IDs ni ARNs hardcodeados: todo viaja por variables/outputs.
- Sin permisos `*` en políticas propias; acceso acotado por prefijo.
- Estado remoto cifrado con locking; `.gitignore` excluye `.terraform/`, `*.tfstate`, `*.tfvars` y `backend.hcl`.
