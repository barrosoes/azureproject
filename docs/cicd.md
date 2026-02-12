# CI/CD

## Branch strategy

- `feature/*` → DEV
- `staging` → STAGE
- `main` → PROD

## Deploy tags

Você também pode disparar deploys controlados via tags:
- `deploy-dev-*`
- `deploy-stage-*`
- `deploy-prod-*`

## Workflows

- `.github/workflows/swa-deploy.yml`: deploy por branch
- `.github/workflows/swa-deploy-tag.yml`: deploy por tag

## Secrets necessários no GitHub

Configurar tokens do SWA (um por environment):
- `AZURE_STATIC_WEB_APPS_API_TOKEN_DEV`
- `AZURE_STATIC_WEB_APPS_API_TOKEN_STAGE`
- `AZURE_STATIC_WEB_APPS_API_TOKEN_PROD`

> Segredos devem ser geridos em Key Vault e injetados no runtime/pipeline sem logar valores.

