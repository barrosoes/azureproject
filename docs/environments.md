# Environments (DEV / STAGE / PROD)

Este repositório implementa uma plataforma **single-tenant por practice/site**, com **isolamento por environment**.

## Environments suportados

- **DEV**: desenvolvimento contínuo e validação rápida.
- **STAGE**: homologação (ambiente mais próximo de PROD).
- **PROD**: produção.

## Isolamento e convenções

- **Isolamento por environment**: recursos Azure e configurações não são compartilhados entre DEV/STAGE/PROD.
- **Isolamento por tenant**: cada tenant (practice/site) possui sua própria stack (Front Door, SWA, APIM, Functions, Storage, Key Vault, etc.).

## Variáveis e segredos

### Regras

- **Segredos nunca** ficam no repositório (nem em `.env` versionado).
- **Segredos** devem ficar em **Azure Key Vault** por tenant/environment.
- **Config não sensível** pode ficar em arquivos de configuração por tenant/environment.
- **Client-side vs Server-side**:
  - **Client-side**: apenas variáveis públicas (ex.: IDs públicos), sempre com prefixo que a stack web reconhecer como “public”.
  - **Server-side**: tokens e credenciais (Sanity token, keys Google, CRM, etc.) apenas no backend (Functions) ou em variáveis seguras do runtime.

### Forma de parametrização (IaC)

Para infraestrutura, usamos arquivos `.tfvars` por tenant/environment:

- `infra/terraform/tenants/<tenant>/dev.tfvars`
- `infra/terraform/tenants/<tenant>/stage.tfvars`
- `infra/terraform/tenants/<tenant>/prod.tfvars`

Esses arquivos **não devem conter segredos**. Eles carregam:

- `project`
- `tenant`
- `environment`
- `location`
- nomes/domínios (quando aplicável)

Segredos são referenciados/obtidos via Key Vault na fase de deploy/runtime.

