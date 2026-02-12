# Sanity Studio

Este diretório contém um **Sanity Studio** mínimo (schemas, estrutura e scripts) para servir como base.

## Rodar localmente

```bash
cd sanity
npm i
npm run dev
```

Configure as variáveis:
- `SANITY_STUDIO_PROJECT_ID`
- `SANITY_STUDIO_DATASET`

## Single-tenant

Para single-tenant, você pode usar:
- 1 dataset por tenant (ex.: `example-practice-prod`)
ou
- 1 project por tenant (isolamento mais forte).

## SAML SSO (requirement do spec)

O SAML SSO do Sanity é configurado **no painel/admin do Sanity** (não via código no repo). Para cumprir o spec:

- Habilitar SAML/SSO no Sanity para a organização/projeto
- Configurar o IdP corporativo (Azure AD/Okta/etc.)
- Restringir acesso ao Studio para staff autenticado via SSO

Referência: documentar no `docs/sanity.md` o checklist e evidências (prints/IDs), já que isso vive fora do Git.

