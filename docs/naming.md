# Naming Convention (single-tenant)

## Objetivo

Garantir nomes **determinísticos** e fáceis de operar para recursos Azure por **tenant** e **environment**.

## Identificadores

- `project`: identificador curto do projeto (ex.: `azp`)
- `tenant`: kebab-case do practice/site (ex.: `example-practice`)
- `env`: `dev` | `stage` | `prod`
- `region`: região curta (ex.: `eus`, `wus2`, `brs`)

## Padrão base

Use o padrão:

`<project>-<tenant>-<env>-<resource>`

Onde `<resource>` é uma sigla consistente.

## Siglas recomendadas

- `rg`: resource group
- `fd`: front door
- `waf`: waf policy (quando nomeado separadamente)
- `swa`: static web app
- `apim`: api management
- `func`: function app / functions
- `st`: storage account
- `tbl`: table storage (logical)
- `kv`: key vault
- `mon`: monitor/insights (logical)
- `acs`: communication services

## Exemplos

Para `project=azp`, `tenant=example-practice`, `env=dev`:

- Resource Group: `azp-example-practice-dev-rg`
- Front Door: `azp-example-practice-dev-fd`
- Static Web App: `azp-example-practice-dev-swa`
- APIM: `azp-example-practice-dev-apim`
- Functions: `azp-example-practice-dev-func`
- Storage Account: `azp-example-practice-dev-st`
- Key Vault: `azp-example-practice-dev-kv`

## Tags (recomendado)

Aplicar tags em todos os recursos:

- `project=<project>`
- `tenant=<tenant>`
- `environment=<env>`
- `owner=<time|pessoa>`
- `costCenter=<valor>`

