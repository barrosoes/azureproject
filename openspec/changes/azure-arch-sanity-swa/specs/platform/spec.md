## ADDED Requirements

### Requirement: The platform MUST support isolated DEV/STAGE/PROD environments
The platform MUST support at least three environments (DEV, STAGE, PROD). Each environment MUST have isolated resources and configuration such that changes in one environment do not impact the others.

#### Scenario: Environment isolation
- **WHEN** a configuration value (e.g., API base URL or integration key) is changed in DEV
- **THEN** STAGE and PROD MUST remain unchanged

### Requirement: Public traffic MUST enter through Azure Front Door
All public HTTP(S) traffic for each tenant (practice/site) MUST terminate at Azure Front Door, which MUST provide TLS termination and WAF protection before routing to the application origin (Azure Static Web Apps).

#### Scenario: User accesses the site over HTTPS
- **WHEN** a user requests `https://<tenant-domain>/`
- **THEN** the request MUST terminate TLS at Azure Front Door
- **AND** Azure Front Door MUST route the request to the correct SWA origin for that tenant

#### Scenario: Malicious request is blocked at the edge
- **WHEN** a request matches an active WAF rule at Azure Front Door
- **THEN** Azure Front Door MUST block the request
- **AND** the request MUST NOT be forwarded to the origin

### Requirement: Front Door routing MUST support tenant isolation
The platform MUST support a single-tenant deployment model where each tenant has an isolated stack. Azure Front Door routing configuration MUST ensure that requests for one tenant are never routed to another tenant’s origin.

#### Scenario: Request for tenant A is routed to tenant A only
- **WHEN** a user requests a URL under tenant A’s hostname
- **THEN** Azure Front Door MUST route only to tenant A’s SWA origin
- **AND** Azure Front Door MUST NOT route to any origin belonging to tenant B

### Requirement: Static Web Apps MUST host Next.js (client-side and server-side)
Each tenant’s web application MUST be deployed as an Azure Static Web Apps instance running Next.js, supporting both client-side delivery and server-side functionality required by the app.

#### Scenario: Client-side assets are served
- **WHEN** a browser requests static assets (e.g., JS/CSS/images)
- **THEN** SWA MUST serve the assets for the requested tenant

#### Scenario: Server-side execution is required
- **WHEN** a request requires server-side behavior (e.g., SSR route or server-side API call)
- **THEN** the platform MUST execute the server-side part as defined by the SWA/Next.js deployment model

### Requirement: Redirect rules MUST be stored and retrieved from Azure Table Storage
Redirect rules MUST be stored in Azure Table Storage (Redirects). The web app MUST be able to fetch redirects and apply them consistently.

#### Scenario: Redirect rule exists
- **WHEN** a request targets a path that matches a redirect rule in Table Storage
- **THEN** the platform MUST respond with the configured HTTP redirect status code
- **AND** the response MUST include the configured target URL

#### Scenario: No redirect rule exists
- **WHEN** a request targets a path that does not match any redirect rule
- **THEN** the platform MUST serve the normal application content for that route

### Requirement: Redirect evaluation MUST be efficient and cache-aware
Redirect resolution MUST be designed to avoid excessive backend lookups. The system MUST define a caching strategy (e.g., TTL) for redirect data appropriate to expected update frequency.

#### Scenario: Redirects are cached
- **WHEN** redirect rules have been fetched recently within the defined TTL
- **THEN** subsequent redirect checks MUST use cached data
- **AND** the platform MUST NOT query Table Storage on every request

### Requirement: Content authoring MUST be managed in Sanity
Content authoring MUST occur in Sanity Studio. Content MUST be stored in a Sanity-backed data store (Content Lake), and the web app MUST consume content in a consistent, environment-aware manner.

#### Scenario: Staff accesses Sanity Studio
- **WHEN** a staff member navigates to Sanity Studio
- **THEN** they MUST be able to authenticate and access the content workspace for the tenant

#### Scenario: Web app consumes published content
- **WHEN** content is published in Sanity for a tenant
- **THEN** the tenant’s web app MUST be able to retrieve and render that content

### Requirement: Staff authentication to Sanity MUST use SAML SSO
Staff access to Sanity Studio MUST be protected by SAML SSO.

#### Scenario: Successful SAML login
- **WHEN** a staff member initiates login to Sanity Studio
- **THEN** the authentication flow MUST use SAML SSO
- **AND** access MUST be granted only after successful SSO assertion validation

### Requirement: Automation for content workflows MUST run as Azure-deployed functions
Any Sanity workflow automation (e.g., webhooks, validations, enrichment, or publishing helpers) MUST run as functions deployed to Azure (Sanity Functions).

#### Scenario: Sanity triggers a webhook
- **WHEN** Sanity emits a webhook event for a content change
- **THEN** the Azure-deployed function MUST receive and process the event
- **AND** the function MUST authenticate/validate the request according to the integration’s security model

### Requirement: API traffic MUST be mediated by Azure API Management
All server-side API access from the web tier to backend services MUST go through Azure API Management (APIM). APIM MUST enforce rate limits and CORS and MUST route requests to Azure Functions.

#### Scenario: API request is accepted and forwarded
- **WHEN** the web app makes an API request to the platform
- **THEN** APIM MUST apply the configured rate limit policy
- **AND** APIM MUST forward the request to the correct Azure Function endpoint

#### Scenario: CORS denies a request
- **WHEN** a request origin is not allowed by the CORS policy
- **THEN** APIM MUST reject the request according to the policy

### Requirement: Backend compute MUST be implemented in Azure Functions
Backend endpoints MUST be implemented using Azure Functions. Functions MUST not expose public endpoints directly if APIM is the designated gateway.

#### Scenario: Function is invoked via APIM
- **WHEN** APIM receives a valid request for a backend operation
- **THEN** APIM MUST invoke the corresponding Azure Function
- **AND** the function MUST execute the operation and return a response to APIM

### Requirement: Communication features MUST use Azure Communication Services via the backend
Any platform communication features (e.g., messaging/notifications) MUST use Azure Communication Services, accessed via backend functions (not directly from the browser unless explicitly required and secured).

#### Scenario: Backend triggers a communication action
- **WHEN** a backend function needs to send a communication event
- **THEN** it MUST call Azure Communication Services using tenant-appropriate credentials
- **AND** it MUST handle failures with retry and/or error reporting according to design

### Requirement: Third-party integrations MUST be configurable per environment and tenant
Integrations (e.g., reCAPTCHA, Maps, GTM, GA4, OneTrust, CRM, Mux/chatbot) MUST be enabled/disabled and configured via environment/tenant configuration, not hardcoded.

#### Scenario: Integration disabled in an environment
- **WHEN** an integration is disabled for a tenant/environment
- **THEN** the web app MUST not load or call that integration

#### Scenario: Different tenants use different keys
- **WHEN** tenant A and tenant B have different integration keys/config
- **THEN** each tenant’s stack MUST use only its own configuration values

### Requirement: Privacy and consent MUST gate tracking integrations
Tracking/analytics integrations (e.g., GTM/GA4) MUST be gated by user consent (e.g., via OneTrust), according to the configured privacy policy.

#### Scenario: User rejects analytics consent
- **WHEN** a user declines analytics/tracking consent
- **THEN** the platform MUST NOT initialize analytics tags for that user session

#### Scenario: User accepts analytics consent
- **WHEN** a user accepts analytics/tracking consent
- **THEN** the platform MUST initialize only the approved analytics tags as configured

### Requirement: Secrets MUST be stored in Azure Key Vault and never committed
All secrets (API keys, connection strings, signing keys) MUST be stored in Azure Key Vault. Secrets MUST NOT be committed to source control or embedded in client-side bundles.

#### Scenario: Function needs a secret
- **WHEN** an Azure Function requires a secret to call an external/internal dependency
- **THEN** it MUST retrieve the secret via Key Vault (directly or via managed configuration)
- **AND** the secret MUST NOT be logged in plaintext

#### Scenario: Client-side code is built
- **WHEN** the web app is built for deployment
- **THEN** secrets MUST NOT be included in the client-side output artifacts

### Requirement: Observability MUST provide tenant-aware diagnostics
The platform MUST provide logs and key metrics sufficient to operate the system. Telemetry MUST include tenant and environment identifiers to support isolation and troubleshooting.

#### Scenario: Request correlation across edge and backend
- **WHEN** a user request triggers calls from Front Door to SWA to APIM to Functions
- **THEN** logs MUST allow correlation of the flow using a consistent correlation identifier strategy
- **AND** telemetry MUST record tenant/environment identifiers

#### Scenario: Operational alerting
- **WHEN** error rate or latency breaches a defined threshold
- **THEN** the system MUST generate an operational alert for the impacted tenant/environment

### Requirement: CI/CD MUST build and deploy per tenant and environment
The platform MUST define a CI/CD process that builds and deploys each tenant’s SWA (and related components as applicable) to the correct environment with reproducible configuration.

#### Scenario: Deploy pipeline runs on content update or commit
- **WHEN** content updates or repository commits occur per the chosen branch strategy
- **THEN** the CI/CD pipeline MUST build and deploy the tenant’s artifact(s) to the targeted environment

### Requirement: Single-tenant duplication MUST be deterministic
Because the model is single-tenant, the infrastructure and configuration for a tenant MUST be duplicable using a deterministic pattern (naming, configuration shape, and secrets) to create a new tenant stack.

#### Scenario: New tenant is provisioned
- **WHEN** a new tenant needs to be created
- **THEN** the platform MUST be able to provision a new isolated stack using the standard pattern
- **AND** the new tenant MUST not share secrets or data stores with existing tenants unless explicitly designed