## Why

Precisamos de uma especificação clara e testável para implementar (ou validar) a arquitetura Azure do site (Next.js em Static Web Apps) integrada com Sanity e serviços auxiliares, garantindo segurança, observabilidade e padrões de edge (Front Door) de forma repetível por tenant (practice/site).

## What Changes

- Documentar requisitos e cenários testáveis para a arquitetura representada no diagrama (fluxos web, CMS, redirects, APIs, integrações e segurança).
- Padronizar a camada de edge em **Azure Front Door** (TLS/SSL + WAF + roteamento/caching) para acesso público.
- Definir como redirects são armazenados e resolvidos (Azure Table Storage) e como o front consome essas regras.
- Definir o papel de APIM (CORS + rate limits + gateway) e Azure Functions no backend.
- Definir como segredos e chaves são geridos via Key Vault.
- Estabelecer requisitos mínimos de CI/CD e observabilidade.
- Definir o modelo **single-tenant**: uma stack por practice/site (replicada por tenant).

## Capabilities

### New Capabilities

- `platform`: Especificação única da arquitetura da plataforma (edge, web, CMS, redirects, APIs, integrações, segurança, observabilidade e modelo single-tenant).

### Modified Capabilities

<!-- Sem specs existentes no repositório; não há capacidades modificadas. -->

## Impact

- **Infra/Plataforma**: Azure Front Door, Static Web Apps, Table Storage, Key Vault, APIM, Functions, Communication Services.
- **Integrações externas**: Sanity, Mux (chatbot TBC), Google (reCAPTCHA/Maps/GTM/GA4), OneTrust, CRM (D365/BoxyHQ).
- **Operação**: necessidade de padrões de ambientes (dev/stage/prod), isolamento por tenant e monitoração/alerting.
