# Sanity (CMS) Setup

Este repositório assume:
- Conteúdo em **Sanity Content Lake**
- Autoria em **Sanity Studio**
- Automação via **webhooks/“Sanity Functions”** (implementadas/hosteadas no Azure)
- Acesso staff protegido por **SAML SSO**

## 6.1 Sanity Studio e workspace por tenant

Recomendação (single-tenant):
- 1 dataset por tenant **ou** 1 project por tenant (dependendo de isolamento desejado)
- Variáveis por tenant/environment para o app web:
  - `SANITY_PROJECT_ID`
  - `SANITY_DATASET`
  - `SANITY_READ_TOKEN` (somente server-side)

O app web já possui um client Sanity em `web/src/lib/sanity.ts`.

## 6.2 SAML SSO (staff)

No Sanity, configurar SAML/SSO com o provedor de identidade corporativo.
Checklist mínimo:
- Entity ID / ACS / SSO URL
- certificados
- grupos/roles para controlar acesso por tenant

## 6.3 Webhooks / Automation (Azure)

Estratégia recomendada:
- Sanity Webhooks → APIM → Azure Functions
- Validar assinatura/segredo do webhook
- Logar `x-correlation-id` repassado do APIM

## 6.4 Cache invalidation (redirects/conteúdo)

O repositório implementa cache simples de redirects no `web/src/lib/redirects.ts` (TTL).
Opções para invalidação:
- Webhook de conteúdo → Function → invalidar cache (depende da estratégia; em edge é mais limitado)
- Reduzir TTL em ambientes com muita mudança

