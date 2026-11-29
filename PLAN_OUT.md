# Output de `terraform plan`

> Reemplazar este contenido con el resultado real de tu ejecución.

```bash
cd environments/dev
terraform plan -out=tfplan
terraform show -no-color tfplan > plan.txt
```

## Resultado

```text
<pegar aquí el output de terraform plan>
```

Resumen esperado: `Plan: 17 to add, 0 to change, 0 to destroy.`
(VPC, 2 subredes, 2 route tables, 2 asociaciones, S3 endpoint, default SG, 2 roles, 1 policy y 3 attachments.)

## Capturas

<!-- ![plan](docs/plan.png) -->
