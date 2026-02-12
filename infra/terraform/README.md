# Terraform IaC

Este diretório inicializa a base de **Infrastructure as Code** para a plataforma **single-tenant**.

## Estrutura

- `modules/platform/`: módulo base da stack por tenant/environment (RG, KV, Storage, etc.)
- `tenants/<tenant>/*.tfvars`: parâmetros por tenant e environment (SEM segredos)

## Como usar (exemplo)

```bash
cd infra/terraform
terraform init
terraform plan -var-file="tenants/example-practice/dev.tfvars"
```

> Observação: este repositório não aplica recursos automaticamente (sem credenciais Azure configuradas). Os próximos passos do change irão evoluir os módulos e pipelines.

