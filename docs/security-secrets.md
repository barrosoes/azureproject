# Security & Secrets

## Regras

- Segredos (tokens, chaves, connection strings) **NUNCA** devem ficar no repositório.
- Segredos devem ser armazenados em **Azure Key Vault** por tenant/environment.
- No app web (`web/`), apenas variáveis `NEXT_PUBLIC_*` podem ir para o bundle do browser.

## Key Vault RBAC

O Terraform já habilita Key Vault com RBAC e cria role assignments:
- Azure Functions: **Key Vault Secrets User**
- APIM: **Key Vault Secrets User**

## Validação do bundle (client-side)

Ao buildar o app web, revise se não há segredos expostos:
- Conferir `.env`/env vars utilizadas em código client
- Evitar acessar `process.env.*` sem prefixo `NEXT_PUBLIC_` em componentes client

