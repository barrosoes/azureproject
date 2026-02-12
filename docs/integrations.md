# Integrations (placeholders)

Este repositório contém scaffolding para:
- OneTrust (consentimento)
- GTM/GA4 (tracking)
- reCAPTCHA (validação anti-bot)
- CRM (D365/BoxyHQ) via backend

## OneTrust

Configurar `NEXT_PUBLIC_ONETRUST_DOMAIN_SCRIPT` (ID do Domain Script).
O app injeta o script em `web/src/app/layout.tsx`.

## GTM/GA4

Configurar `NEXT_PUBLIC_GTM_ID` / `NEXT_PUBLIC_GA4_ID`.

O GTM está **gated por consentimento** via OneTrust:

- Defina `NEXT_PUBLIC_ONETRUST_GTM_GROUPS` com os IDs de grupo permitidos (CSV).
  - Ex.: `C0002` (valor comum para “Performance/Analytics”, mas confirme no seu OneTrust).
- O GTM só é carregado quando `window.OnetrustActiveGroups` contém algum desses IDs.

## reCAPTCHA

Configurar `NEXT_PUBLIC_RECAPTCHA_SITE_KEY` (público) e manter a secret key **apenas no backend**.

## CRM

Recomendado: integrar via Functions/APIM (server-side) para não expor credenciais.

