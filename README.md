# Azure Project — plataforma single-tenant (Azure Front Door + SWA + APIM + Functions + Sanity)

Este repositório contém uma referência de **plataforma web single-tenant** por *practice/site*, com **isolamento por environment** (DEV/STAGE/PROD), infraestrutura em **Terraform**, e aplicações em **Next.js** (SWA) + **Sanity Studio** + **Azure Functions** (backend).

## Visão geral

- **Web**: Next.js em `web/` (foco em conteúdo via Sanity e redirects dinâmicos via Table Storage).
- **CMS**: Sanity Studio em `sanity/` (base mínima de schemas).
- **Backend**: Azure Functions (scaffolding) em `backend-functions/`.
- **Infra (IaC)**: Terraform em `infra/terraform/` com módulo `modules/platform` e `tfvars` por tenant/environment.
- **CI/CD**: GitHub Actions para deploy do Static Web Apps por branch e por tag.
- **Documentação operacional**: em `docs/`.
- **OpenSpec**: artefatos de especificação/mudança em `openspec/` (workflow spec-driven).

## Arquitetura (alto nível)

```mermaid
flowchart LR
  User[User] --> FrontDoor[Azure_Front_Door]
  FrontDoor --> SWA[Azure_Static_Web_Apps_Nextjs]
  FrontDoor --> APIM[Azure_API_Management]
  APIM --> Functions[Azure_Functions]
  Functions --> TableStorage[Azure_Table_Storage_Redirects]
  Functions --> KeyVault[Azure_Key_Vault]
  SWA --> SanityCDN[Sanity_Content_Lake]
```

> Observação: alguns detalhes (WAF, headers, observability, DNS/Cloudflare, etc.) estão documentados em `docs/`.

## Estrutura do repositório

- **`.github/workflows/`**: pipelines de deploy do SWA
  - `swa-deploy.yml`: deploy por branch (`feature/**`→dev, `staging`→stage, `main`→prod)
  - `swa-deploy-tag.yml`: deploy por tag (`deploy-*-*`)
- **`infra/terraform/`**: IaC Terraform
  - `modules/platform/`: módulo da stack por tenant/environment
  - `tenants/<tenant>/{dev,stage,prod}.tfvars`: parâmetros (sem segredos)
- **`web/`**: app Next.js
- **`backend-functions/`**: backend (Functions) — scaffolding/placeholder
- **`sanity/`**: Sanity Studio
- **`docs/`**: guias (ambientes, secrets, naming, CI/CD, integrações, provisionamento, verificação)
- **`openspec/`**: configuração e mudanças no formato OpenSpec

## Pré-requisitos

- **Node.js**: recomendado **Node 20+**
- **Terraform**: instalado para operar `infra/terraform/`
- **Acesso Azure** (para `apply`): subscription + permissões adequadas + autenticação (ex.: `az login`)

## Como rodar localmente

### Web (Next.js)

1) Configure variáveis de ambiente:

```bash
cd web
cp .env.example .env.local
```

2) Instale e rode:

```bash
npm install
npm run dev
```

### Sanity Studio

```bash
cd sanity
npm install
npm run dev
```

Variáveis esperadas (ver `sanity/README.md`):
- `SANITY_STUDIO_PROJECT_ID`
- `SANITY_STUDIO_DATASET`

### Backend (Functions — scaffolding)

```bash
cd backend-functions
npm install
npm run build
npm start
```

## Variáveis e segredos

- **Nunca** versionar segredos (tokens, keys, connection strings).
- No `web/`, apenas variáveis `NEXT_PUBLIC_*` são seguras para o browser.
- Exemplo de `.env` para o `web/`: veja `web/.env.example`.

Guia: `docs/security-secrets.md` e `docs/environments.md`.

## Infraestrutura (Terraform)

Documentação base:
- `infra/terraform/README.md`
- `docs/provision-new-tenant.md`

Exemplo (plan/apply com `.tfvars`):

```bash
cd infra/terraform
terraform init
terraform plan  -var-file="tenants/<tenant>/dev.tfvars"
terraform apply -var-file="tenants/<tenant>/dev.tfvars"
```

### DNS (Cloudflare) e validação de domínio

Após provisionar, seguir o guia em `docs/provision-new-tenant.md` para criar:
- **CNAME** do host (ex.: `site`) para o target do Front Door
- **TXT** `_dnsauth.<host>` para validação do custom domain

## CI/CD (GitHub Actions)

Guia: `docs/cicd.md`

### Workflows

- **Deploy por branch**: `.github/workflows/swa-deploy.yml`
  - `feature/**` → **DEV**
  - `staging` → **STAGE**
  - `main` → **PROD**
- **Deploy por tag**: `.github/workflows/swa-deploy-tag.yml`
  - `deploy-dev-*`, `deploy-stage-*`, `deploy-prod-*`

### Secrets necessários (GitHub)

Tokens do Static Web Apps (um por environment):
- `AZURE_STATIC_WEB_APPS_API_TOKEN_DEV`
- `AZURE_STATIC_WEB_APPS_API_TOKEN_STAGE`
- `AZURE_STATIC_WEB_APPS_API_TOKEN_PROD`

## Documentação e verificação

- **Checklist manual**: `docs/verification.md`
- **Environments**: `docs/environments.md`
- **Naming**: `docs/naming.md`
- **Integrações (OneTrust/GTM/reCAPTCHA/CRM)**: `docs/integrations.md`
- **Sanity (SAML/SSO + webhooks)**: `docs/sanity.md`

## OpenSpec (spec-driven)

Config: `openspec/config.yaml`

As mudanças/artefatos ficam em `openspec/changes/` (proposal/specs/design/tasks).  
Se você usa o CLI do OpenSpec, rode os comandos a partir da raiz do repo.

