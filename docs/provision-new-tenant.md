# Provisionar novo tenant (single-tenant)

## 1. Criar parâmetros do tenant

Crie uma pasta:

`infra/terraform/tenants/<tenant>/`

Com arquivos por environment (sem segredos):
- `dev.tfvars`
- `stage.tfvars`
- `prod.tfvars`

Exemplo (baseado em `example-practice`):

- `project`
- `tenant`
- `environment`
- `location`
- `front_door_custom_domain_host_name` (ex.: `site.platformengineering.com.br`)

## 2. Rodar Terraform (plan/apply)

```bash
cd infra/terraform
terraform init
terraform plan -var-file="tenants/<tenant>/prod.tfvars"
terraform apply -var-file="tenants/<tenant>/prod.tfvars"
```

## 3. DNS (Cloudflare)

Depois do apply, criar registros:
- **CNAME** `site` → `front_door_custom_domain_cname_target`
- **TXT** `_dnsauth.site` → `front_door_custom_domain_validation_token`

## 4. Segredos (Key Vault)

Criar segredos por tenant/environment:
- `SANITY_READ_TOKEN`
- chaves Google (reCAPTCHA, Maps)
- credenciais CRM

## 5. Deploy do app (SWA)

Configurar secrets no GitHub e disparar pipeline (branch ou deploy tag).

