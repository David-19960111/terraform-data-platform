# Infraestructura base de datos – Terraform + LocalStack (Pre-entrega 1)

Andamiaje e ingesta de la plataforma de datos: backend remoto con locking, red privada optimizada para S3, identidades IAM de mínimo privilegio y streaming en tiempo real con **AWS Kinesis Data Streams** y **Kinesis Data Firehose**. 

Todo se despliega localmente en **LocalStack**, emulando el comportamiento exacto de AWS (`tflocal` redirige las llamadas a `http://localhost:4566`).

## Estructura

```
.
├── bootstrap/            # Bucket S3 + tabla DynamoDB para state remoto y locking
├── environments/
│   └── dev/              # Configuración y orquestación del entorno dev
│       ├── backend.tf
│       ├── main.tf
│       ├── outputs.tf
│       ├── terraform.tfvars.example
│       └── variables.tf
├── modules/
│   ├── identity/         # Roles IAM (procesamiento y auditoría) bajo mínimo privilegio
│   ├── kinesis/          # Kinesis Data Streams y Kinesis Data Firehose
│   │   ├── main.tf
│   │   ├── outputs.tf
│   │   └── variables.tf
│   └── network/          # VPC, subredes privadas, route tables y S3 Gateway Endpoint
├── producer/             # Script productor de eventos sintéticos en Python
│   ├── produce.py
│   └── common.py
|   └──requirements.txt
├── .env.example          # Plantilla para el token de LocalStack
|-- .gitignore
├── docker-compose.yml    # Servicios: LocalStack, PostgreSQL y Flink (JobManager + TaskManager)
├── PLAN_OUTPUT.md        # Evidencia de comandos Terraform y AWS CLI
└── README.md

```

## Recursos que se crean

| Componente | Recursos |
|---|---|
| Bootstrap | Bucket S3 del state (versionado, SSE AES256, bloqueo de acceso público, política solo HTTPS) y tabla DynamoDB `LockID` (PAY_PER_REQUEST, con PITR y cifrado SSE) |
| Network | VPC, 2 subredes privadas en AZ distintas, 1 route table por subred, S3 Gateway Endpoint asociado a ambas route tables, default security group sin reglas |
| Identity | Rol `data-processing` (Lambda / Managed Flink) y rol `audit` de solo lectura (requiere MFA) |

### Seguridad

- **Red:** no hay Internet Gateway, NAT ni IPs públicas. Las subredes no tienen ruta a internet; el tráfico a S3 va por el Gateway Endpoint.
- **Rol de procesamiento:** su política propia permite únicamente `s3:ListBucket` (limitado por condición al prefijo `streaming/`) y `s3:GetObject` / `s3:PutObject` sobre `arn:aws:s3:::<data_bucket_name>/streaming/*`. Sin `*`.
- **Rol de auditoría:** usa las políticas administradas `SecurityAudit` y `ViewOnlyAccess`. Son de solo lectura, pero incluyen acciones `Describe*/List*/Get*` sobre `Resource: "*"`. Se eligieron por ser el estándar de AWS para auditoría; en un entorno productivo se podrían reemplazar por una política propia más acotada.
- **State remoto:** bucket con cifrado SSE (AES256) y locking con DynamoDB.

## Requisitos

- Docker Desktop (mínimo 8 GB de RAM asignados)
- Terraform >= 1.5, Python >= 3.10, AWS CLI
- `terraform-local`, que provee el comando `tflocal`:
  ```bash
  pip install terraform-local
  ```
- Cuenta gratuita en [app.localstack.cloud](https://app.localstack.cloud) (plan Hobby) y su token
- (Opcional) `tflint`

> **Importante:** usá siempre `tflocal` en lugar de `terraform`. Si usás `terraform`, los comandos intentan conectarse a AWS real.

## Despliegue paso a paso

### 1. Levantar LocalStack y los demás servicios

```bash
cp .env.example .env        # completar LOCALSTACK_AUTH_TOKEN (el archivo .env NO se commitea)
docker compose up -d
docker compose ps           # localstack debe figurar como (healthy)
curl http://localhost:4566/_localstack/health
```

### 2. Credenciales de prueba

LocalStack no valida credenciales, pero Terraform y el AWS CLI las exigen:

```bash
export AWS_ACCESS_KEY_ID=test
export AWS_SECRET_ACCESS_KEY=test
export AWS_DEFAULT_REGION=us-east-1
```

(En PowerShell: `$env:AWS_ACCESS_KEY_ID="test"`, etc.)

### 3. Bootstrap del backend (bucket S3 + tabla DynamoDB)

Los nombres deben coincidir con los de `environments/dev/backend.tf` (`tf-state-dev` y `tf-locks`):

```bash
cd bootstrap
tflocal init
tflocal apply -auto-approve
```

<details>
<summary>Alternativa: crear el backend solo con AWS CLI</summary>

```bash
aws --endpoint-url=http://localhost:4566 s3 mb s3://tf-state-dev
aws --endpoint-url=http://localhost:4566 dynamodb create-table \
  --table-name tf-locks \
  --attribute-definitions AttributeName=LockID,AttributeType=S \
  --key-schema AttributeName=LockID,KeyType=HASH \
  --billing-mode PAY_PER_REQUEST
```

Esta variante no configura cifrado SSE en el bucket. Para cumplirlo, agregá:

```bash
aws --endpoint-url=http://localhost:4566 s3api put-bucket-encryption \
  --bucket tf-state-dev \
  --server-side-encryption-configuration \
  '{"Rules":[{"ApplyServerSideEncryptionByDefault":{"SSEAlgorithm":"AES256"}}]}'
```
</details>

### 4. Desplegar el entorno dev

```bash
cd environments/dev
cp terraform.tfvars.example terraform.tfvars   # revisar region, CIDR y data_bucket_name
tflocal init
tflocal validate
tflint                                          # opcional
tflocal plan
tflocal apply -auto-approve
```

> **Avisos esperados (inofensivos):**
> - `tflocal` muestra un cartel de deprecación (fue reemplazado por `lstk`). Sigue funcionando.
> - Warning por `dynamodb_table` deprecado a favor de `use_lockfile`. Se mantiene DynamoDB porque es el mecanismo de locking requerido.

### 5. Verificar

```bash
tflocal output

aws --endpoint-url=http://localhost:4566 ec2 describe-vpcs \
  --filters "Name=tag:Name,Values=dataplatform-dev-vpc"

aws --endpoint-url=http://localhost:4566 ec2 describe-subnets
aws --endpoint-url=http://localhost:4566 ec2 describe-route-tables
aws --endpoint-url=http://localhost:4566 ec2 describe-vpc-endpoints
```

En `describe-vpc-endpoints` debe verse un endpoint con `VpcEndpointType: Gateway`, `ServiceName: com.amazonaws.us-east-1.s3` y las **dos route tables** privadas en `RouteTableIds`.

La salida de `plan`, `apply` y `describe-vpc-endpoints` está en [`PLAN_OUTPUT.md`](PLAN_OUTPUT.md).

### 6. Apagar

```bash
cd environments/dev
tflocal destroy           # opcional: elimina los recursos de dev
cd ../..
docker compose down
rm -f bootstrap/terraform.tfstate bootstrap/terraform.tfstate.backup
```

> **LocalStack no persiste datos.** Al apagarlo se pierden los recursos, el bucket y la tabla de locks. Para volver a trabajar hay que repetir desde el paso 1 (incluido el bootstrap).
>
> El bucket del bootstrap tiene `prevent_destroy = true`, por lo que `tflocal destroy` dentro de `bootstrap/` es rechazado. Es intencional; en LocalStack alcanza con `docker compose down`.
>
> El state local del bootstrap se borra al apagar porque queda desactualizado respecto de LocalStack.

## Outputs (inputs de la próxima pre-entrega)

`vpc_id`, `private_subnet_ids`, `s3_gateway_endpoint_id`, `data_processing_role_arn`, `audit_role_arn`.

Desde otro stack se pueden consumir con `terraform_remote_state` apuntando a `dev/base-infra/terraform.tfstate` en el bucket `tf-state-dev`.

## Reutilización en otros entornos

Para crear `prod`:

1. Copiar `environments/dev/` a `environments/prod/`.
2. Cambiar el `key` del backend (`prod/base-infra/terraform.tfstate`).
3. Ajustar `environment`, `vpc_cidr` y `data_bucket_name` en `terraform.tfvars`.

Los módulos no se modifican: todo lo específico del entorno entra por variables.

## Extender el rol para Flink (próximas pre-entregas)

Adjuntar una política adicional al rol de procesamiento con permisos como `kinesis:DescribeStream`, `kinesis:GetShardIterator`, `kinesis:GetRecords` y `kinesis:ListShards` sobre el ARN concreto del stream (nunca `*`).

## Buenas prácticas aplicadas

- Sin IDs ni ARNs hardcodeados: todo viaja por variables y outputs.
- Sin permisos `*` en políticas propias; acceso acotado por prefijo.
- Módulos reutilizables y entornos separados.
- `.terraform/`, state local, `terraform.tfvars`, `.env` y `localstack_providers_override.tf` excluidos del repositorio. `.terraform.lock.hcl` sí se versiona.

# Pre Entrega 2

## Validación de la ingesta (LocalStack)

### Evento de prueba
```bash
aws --endpoint-url=http://localhost:4566 --region us-east-1 kinesis put-record --stream-name dataplatform-dev-stream --partition-key prueba --data $'{"test":"hola"}\n' --cli-binary-format raw-in-base64-out
```

### Registros por shard (producer en Python, 100 registros, 0 fallidos)
| ShardId | Registros |
|---|---|
| shardId-000000000000 | 60 |
| shardId-000000000001 | 40 |

### Archivos generados por Firehose
```bash
aws --endpoint-url=http://localhost:4566 --region us-east-1 s3 ls s3://dataplatform-dev-data-lake/ingesta/ --recursive
```
```text
2026-12-07 22:36:24       4045 ingesta/year=!{timestamp:yyyy}/month=!{timestamp:MM}/day=!{timestamp:dd}/2026/12/07/22/dataplatform-dev-firehose-2026-12-07-22-36-24-d41c8f0d-d539-498f-9118-77df85268654
```

Nota: en LocalStack las expresiones `!{timestamp:...}` del prefijo aparecen sin evaluar. No se probó en AWS real.