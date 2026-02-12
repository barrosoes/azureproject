## 1. Foundation (Repo, Environments, Naming)

- [x] 1.1 Definir environments (dev/stage/prod) e padrão de variáveis/segredos por ambiente
- [x] 1.2 Definir naming convention por tenant (practice/site) para recursos Azure (FrontDoor/SWA/APIM/Functions/Storage/KeyVault)
- [x] 1.3 Escolher e inicializar IaC (Bicep ou Terraform) com módulos reutilizáveis por tenant

## 2. Core Infrastructure (Single-tenant Stack)

- [x] 2.1 Provisionar resource group (ou padrão equivalente) por tenant/ambiente
- [x] 2.2 Provisionar Azure Static Web Apps (SWA) por tenant/ambiente
- [x] 2.3 Provisionar Azure Front Door (WAF + TLS + routing) por tenant/ambiente
- [x] 2.4 Provisionar Azure API Management (APIM) por tenant/ambiente
- [x] 2.5 Provisionar Azure Functions por tenant/ambiente
- [x] 2.6 Provisionar Azure Table Storage (Redirects) e definir schema (PartitionKey/RowKey) para regras
- [x] 2.7 Provisionar Azure Key Vault e habilitar RBAC/policies para consumo por Functions/APIM/pipelines
- [x] 2.8 (Opcional) Provisionar Azure Communication Services e integrar permissões para Functions

## 3. Edge (Front Door) Configuration

- [x] 3.1 Configurar custom domains por tenant e certificados (TLS) no Front Door
- [x] 3.2 Configurar WAF policy (baseline) e regras de bloqueio/allowlist conforme necessidade
- [x] 3.3 Configurar origin(s) e routing rules para enviar tráfego para o SWA correto do tenant
- [x] 3.4 Configurar headers de segurança e caching strategy (se aplicável) no edge

## 4. Web App (Next.js on SWA)

- [x] 4.1 Criar app Next.js mínimo (client + server) com suporte a configuração por ambiente
- [x] 4.2 Configurar variáveis públicas vs privadas (garantir que segredos não vão para o bundle)
- [x] 4.3 Adicionar Storybook (conforme diagrama) e pipeline/host (se aplicável ao fluxo)
- [x] 4.4 Implementar “fetch redirects” e aplicação de redirects com cache/TTL
- [x] 4.5 Implementar consumo de conteúdo do Sanity no runtime/build (conforme estratégia definida)

## 5. API Layer (APIM + Functions)

- [x] 5.1 Criar Functions (skeleton) para endpoints necessários (incluindo integração com Communication Services)
- [x] 5.2 Configurar APIM: APIs, operations e backends apontando para Functions
- [x] 5.3 Implementar políticas APIM de CORS por ambiente e rate limiting por tenant
- [x] 5.4 Implementar autenticação/autorização para APIs (se aplicável) e hardening básico

## 6. CMS & Automation (Sanity)

- [x] 6.1 Configurar Sanity Studio e workspace por tenant (modelos/datasets conforme necessário)
- [x] 6.2 Configurar SAML SSO para acesso staff ao Sanity Studio
- [x] 6.3 Implementar e publicar Sanity Functions no Azure (webhooks/automations)
- [x] 6.4 Definir e implementar estratégia de invalidação/atualização de cache de redirects/conteúdo (se necessário)

## 7. Integrations (Client + Server)

- [x] 7.1 Integrar reCAPTCHA e Maps (com chaves por ambiente/tenant via Key Vault/config)
- [x] 7.2 Integrar OneTrust e garantir gating de analytics (GTM/GA4) por consentimento
- [x] 7.3 Integrar CRM (D365/BoxyHQ) via backend (Functions/APIM), com retries e observabilidade
- [x] 7.4 Integrar Mux/chatbot (TBC) seguindo o modelo definido (client/server) e controles de privacidade

## 8. Security & Secrets

- [x] 8.1 Mover todos os segredos para Key Vault (nenhum segredo em repositório)
- [x] 8.2 Configurar identidades/roles para Functions/APIM/pipelines acessarem Key Vault com least privilege
- [x] 8.3 Validar que client bundle não contém segredos (auditoria simples no build output)

## 9. Observability & Ops

- [x] 9.1 Definir padrão de logging (incluindo tenant/environment) para SWA/APIM/Functions
- [x] 9.2 Implementar correlation ID entre Front Door → SWA → APIM → Functions
- [x] 9.3 Configurar métricas e alertas (latência, erro, rate limiting, disponibilidade) por tenant/ambiente

## 10. CI/CD

- [x] 10.1 Criar pipeline de build/deploy para SWA por ambiente (dev/stage/prod)
- [x] 10.2 Implementar “deploy tag” (ou mecanismo equivalente) para releases controlados
- [x] 10.3 Integrar pipeline com Key Vault para obter segredos sem expor em logs

## 11. Verification

- [x] 11.1 Validar requisitos do spec (edge, redirects, APIM policies, secrets, consent gating) com checklist/manual test
- [x] 11.2 Documentar como provisionar um novo tenant (passos + parâmetros IaC) e validar isolamento
