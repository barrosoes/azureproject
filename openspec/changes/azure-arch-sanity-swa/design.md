## Context

Este change documenta o desenho de referência mostrado no diagrama: um site (Next.js) hospedado em Azure Static Web Apps, com camada de edge (Azure Front Door), conteúdo gerido via Sanity, redirects via Azure Table Storage e APIs mediadas por APIM + Azure Functions. O objetivo é tornar essa arquitetura **repetível** e **operável** em um modelo **single-tenant** (uma stack por practice/site).

**Restrições/assunções importantes:**
- Edge principal: **Azure Front Door** (TLS/SSL + WAF + roteamento/caching).
- Tenancy: **single-tenant** (stack duplicada por tenant).
- O repositório não contém código/infra ainda; este change é o “contrato” de requisitos e um plano de tasks para implementar.

## Goals / Non-Goals

**Goals:**
- Definir uma especificação testável (specs) da arquitetura e seus fluxos principais.
- Formalizar decisões técnicas (edge, tenancy, segurança, integrações, redirects).
- Produzir um checklist de implementação (tasks) para construir a stack por tenant/ambiente.

**Non-Goals:**
- Detalhar implementação linha-a-linha do app Next.js ou do schema de conteúdo do Sanity.
- Escolher ferramentas específicas de observabilidade (ex.: App Insights vs OpenTelemetry collector) além de requisitos mínimos.
- Definir contratos completos de APIs (OpenAPI) neste change (pode ser um change futuro).

## Decisions

### Decision: Azure Front Door como edge principal
**Escolha:** Usar Azure Front Door para TLS termination, WAF, caching e roteamento para o tenant correto.

**Racional:** Integração nativa com Azure, simplificação operacional e padronização de políticas (WAF/routing) por ambiente.

**Alternativas consideradas:**
- Cloudflare como edge: válido se houver padrão corporativo; não escolhido aqui para manter o desenho 100% Azure e reduzir dependências.

### Decision: Single-tenant (stack por practice/site)
**Escolha:** Cada practice/site possui recursos dedicados (SWA, APIM, Functions, Table/Storage e Key Vault), replicados por padrão de naming e IaC.

**Racional:** Isolamento forte, redução de risco de vazamento cross-tenant e simplificação de troubleshooting.

**Trade-off:** Custo operacional maior (mais recursos para gerenciar). Mitigação: IaC + pipelines + padrões.

### Decision: Redirects em Azure Table Storage com cache no app
**Escolha:** Persistir redirects em Table Storage e consumir via fetch no app (com TTL/caching).

**Racional:** Operação simples e custo baixo; adequado para regras relativamente pequenas e com atualização eventual.

**Considerações:** Definir chave de partição/row key e estratégia de cache (TTL, invalidation por webhook/etag) na implementação.

### Decision: APIM como gateway único para backend
**Escolha:** Expor APIs via APIM, aplicando CORS e rate limiting, roteando para Functions.

**Racional:** Centraliza políticas e protege Functions; facilita versionamento e observabilidade.

### Decision: Key Vault para segredos (por tenant e por ambiente)
**Escolha:** Todos os segredos (Sanity tokens, chaves Google, credenciais CRM, etc.) ficam em Key Vault e são consumidos por Functions/APIM/Build pipeline conforme necessário.

**Racional:** Reduz risco de vazamento e padroniza rotação/auditoria.

### Decision: Integrações client-side devem respeitar consentimento
**Escolha:** GA4/GTM (e afins) só inicializam após consentimento (OneTrust).

**Racional:** Alinhamento com privacidade/compliance e melhor governança de tags.

## Risks / Trade-offs

- **[Risco] Complexidade de replicar stacks por tenant** → **Mitigação**: IaC (Bicep/Terraform), módulos reutilizáveis, parâmetros por tenant/ambiente, naming convention.
- **[Risco] Latência ao resolver redirects em storage** → **Mitigação**: caching no app + TTL; considerar warmup e/ou invalidação por evento.
- **[Risco] Exposição indevida de segredos em client bundle** → **Mitigação**: separar variáveis public/private, revisar build output, secret scanning e revisão de pipeline.
- **[Risco] CORS/rate limit mal configurados quebram UX** → **Mitigação**: políticas por ambiente, testes automatizados básicos e rollout gradual.

## Migration Plan

Como este change é uma especificação para implementar uma stack nova, o “deploy” é incremental:
1. Provisionar infraestrutura base por tenant em dev (Front Door + SWA + Key Vault + Table Storage + APIM + Functions).
2. Configurar pipelines e deploy de um app mínimo (Next.js) em SWA.
3. Integrar redirects, conteúdo (Sanity) e APIM/Functions.
4. Habilitar integrações (consentimento, analytics, reCAPTCHA etc.) por feature flags/config.
5. Adicionar observabilidade e alertas.
6. Repetir para stage/prod e para novos tenants.

Rollback: manter versões anteriores do app (SWA) e versões de APIs em APIM; usar deploy tags e ambientes separados para reduzir risco.

## Open Questions

- Qual o volume esperado de regras de redirect (ordem de grandeza) e frequência de atualização?
- O “chatbot (Mux)” é realmente Mux ou outro provedor (TBC), e qual é o modelo de integração (client vs server)?
- O CRM é D365 diretamente ou via BoxyHQ; quais endpoints/credenciais e requisitos de compliance?
