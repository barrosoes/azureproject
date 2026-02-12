locals {
  base_name = "${var.project}-${var.tenant}-${var.environment}"
  # Storage account names: 3-24 chars, lowercase letters/numbers only
  storage_name_computed = substr(lower("${var.project}${replace(var.tenant, "-", "")}${var.environment}st"), 0, 24)
  storage_name          = var.storage_account_name != "" ? var.storage_account_name : local.storage_name_computed

  # Key Vault names: 3-24 chars, alphanumeric and hyphens
  key_vault_name_computed = substr(lower("${local.base_name}-kv"), 0, 24)
  key_vault_name          = var.key_vault_name != "" ? var.key_vault_name : local.key_vault_name_computed

  # Static Web App names can include hyphens; keep deterministic
  static_web_app_name_computed = substr(lower("${local.base_name}-swa"), 0, 40)
  static_web_app_name          = var.static_web_app_name != "" ? var.static_web_app_name : local.static_web_app_name_computed

  # APIM name must be globally unique and alphanumeric (no hyphens)
  apim_name = substr(lower("${var.project}${replace(var.tenant, "-", "")}${var.environment}apim"), 0, 50)

  # Functions
  function_plan_name = substr(lower("${local.base_name}-func-plan"), 0, 40)
  function_app_name  = substr(lower("${local.base_name}-func"), 0, 60)

  # Storage for Functions: 3-24 chars, lowercase letters/numbers only
  function_storage_name = substr(lower("${var.project}${replace(var.tenant, "-", "")}${var.environment}funcst"), 0, 24)

  # Front Door resource names
  front_door_profile_name      = substr(lower("${local.base_name}-fdp"), 0, 40)
  front_door_endpoint_name     = substr(lower("afd-${substr(replace(local.base_name, "-", ""), 0, 20)}"), 0, 50)
  front_door_origin_group_name = substr(lower("${local.base_name}-og"), 0, 40)
  front_door_origin_name       = substr(lower("${local.base_name}-origin"), 0, 40)
  front_door_route_name        = substr(lower("${local.base_name}-route"), 0, 40)

  front_door_custom_domain_name = substr(lower("${local.base_name}-cd"), 0, 40)
}

resource "azurerm_resource_group" "this" {
  name     = var.resource_group_name
  location = var.location

  tags = {
    project     = var.project
    tenant      = var.tenant
    environment = var.environment
  }
}

resource "azurerm_log_analytics_workspace" "this" {
  name                = substr(lower("${local.base_name}-law"), 0, 63)
  location            = azurerm_resource_group.this.location
  resource_group_name = azurerm_resource_group.this.name
  sku                 = "PerGB2018"
  retention_in_days   = 30

  tags = azurerm_resource_group.this.tags
}

resource "azurerm_application_insights" "this" {
  name                = substr(lower("${local.base_name}-appi"), 0, 63)
  location            = azurerm_resource_group.this.location
  resource_group_name = azurerm_resource_group.this.name
  workspace_id        = azurerm_log_analytics_workspace.this.id
  application_type    = "web"

  tags = azurerm_resource_group.this.tags
}

data "azurerm_client_config" "current" {}

resource "azurerm_storage_account" "this" {
  name                     = local.storage_name
  resource_group_name      = azurerm_resource_group.this.name
  location                 = azurerm_resource_group.this.location
  account_tier             = "Standard"
  account_replication_type = "LRS"

  min_tls_version                 = "TLS1_2"
  allow_nested_items_to_be_public = false

  tags = azurerm_resource_group.this.tags
}

resource "azurerm_storage_table" "redirects" {
  name                 = "Redirects"
  storage_account_name = azurerm_storage_account.this.name
}

resource "azurerm_key_vault" "this" {
  name                = local.key_vault_name
  location            = azurerm_resource_group.this.location
  resource_group_name = azurerm_resource_group.this.name
  tenant_id           = data.azurerm_client_config.current.tenant_id

  sku_name                   = "standard"
  purge_protection_enabled   = var.key_vault_purge_protection_enabled
  soft_delete_retention_days = 7
  rbac_authorization_enabled = true

  tags = azurerm_resource_group.this.tags
}

resource "azurerm_static_web_app" "this" {
  name                = local.static_web_app_name
  resource_group_name = azurerm_resource_group.this.name
  location            = azurerm_resource_group.this.location

  sku_tier = var.static_web_app_sku_tier
  sku_size = var.static_web_app_sku_size

  tags = azurerm_resource_group.this.tags
}

data "azurerm_static_web_app" "this" {
  name                = azurerm_static_web_app.this.name
  resource_group_name = azurerm_resource_group.this.name

  depends_on = [azurerm_static_web_app.this]
}

resource "azurerm_service_plan" "functions" {
  name                = local.function_plan_name
  resource_group_name = azurerm_resource_group.this.name
  location            = azurerm_resource_group.this.location

  os_type  = "Linux"
  sku_name = var.function_plan_sku_name

  tags = azurerm_resource_group.this.tags
}

resource "azurerm_storage_account" "functions" {
  name                     = local.function_storage_name
  resource_group_name      = azurerm_resource_group.this.name
  location                 = azurerm_resource_group.this.location
  account_tier             = "Standard"
  account_replication_type = "LRS"

  min_tls_version                 = "TLS1_2"
  allow_nested_items_to_be_public = false

  tags = azurerm_resource_group.this.tags
}

resource "azurerm_linux_function_app" "this" {
  name                = local.function_app_name
  resource_group_name = azurerm_resource_group.this.name
  location            = azurerm_resource_group.this.location

  service_plan_id            = azurerm_service_plan.functions.id
  storage_account_name       = azurerm_storage_account.functions.name
  storage_account_access_key = azurerm_storage_account.functions.primary_access_key

  https_only = true

  app_settings = {
    APPLICATIONINSIGHTS_CONNECTION_STRING = azurerm_application_insights.this.connection_string
    APPINSIGHTS_INSTRUMENTATIONKEY        = azurerm_application_insights.this.instrumentation_key
    WEBSITE_RUN_FROM_PACKAGE              = "1"
  }

  identity {
    type = "SystemAssigned"
  }

  site_config {
    minimum_tls_version = "1.2"

    application_stack {
      node_version = "20"
    }
  }

  tags = azurerm_resource_group.this.tags
}

resource "azurerm_api_management" "this" {
  name                = local.apim_name
  location            = azurerm_resource_group.this.location
  resource_group_name = azurerm_resource_group.this.name

  publisher_name  = var.api_management_publisher_name
  publisher_email = var.api_management_publisher_email

  sku_name = var.api_management_sku_name

  identity {
    type = "SystemAssigned"
  }

  tags = azurerm_resource_group.this.tags
}

resource "azurerm_monitor_diagnostic_setting" "functions" {
  name                       = "diag-functions"
  target_resource_id         = azurerm_linux_function_app.this.id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.this.id

  enabled_log {
    category = "FunctionAppLogs"
  }

  enabled_metric {
    category = "AllMetrics"
  }
}

resource "azurerm_monitor_diagnostic_setting" "apim" {
  name                       = "diag-apim"
  target_resource_id         = azurerm_api_management.this.id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.this.id

  enabled_log {
    category = "GatewayLogs"
  }

  enabled_metric {
    category = "AllMetrics"
  }
}

resource "azurerm_role_assignment" "kv_secrets_user_functions" {
  scope                = azurerm_key_vault.this.id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = azurerm_linux_function_app.this.identity[0].principal_id
}

resource "azurerm_role_assignment" "kv_secrets_user_apim" {
  scope                = azurerm_key_vault.this.id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = azurerm_api_management.this.identity[0].principal_id
}

resource "azurerm_api_management_backend" "functions" {
  name                = "functions-backend"
  resource_group_name = azurerm_resource_group.this.name
  api_management_name = azurerm_api_management.this.name
  protocol            = "http"
  url                 = "https://${azurerm_linux_function_app.this.default_hostname}/api"
}

resource "azurerm_api_management_api" "platform" {
  name                = "platform-api"
  resource_group_name = azurerm_resource_group.this.name
  api_management_name = azurerm_api_management.this.name
  revision            = "1"
  display_name        = "Platform API"
  path                = "platform"
  protocols           = ["https"]

  service_url = azurerm_api_management_backend.functions.url
}

resource "azurerm_api_management_api_operation" "health" {
  operation_id        = "health"
  api_name            = azurerm_api_management_api.platform.name
  api_management_name = azurerm_api_management.this.name
  resource_group_name = azurerm_resource_group.this.name

  display_name = "Health"
  method       = "GET"
  url_template = "/health"
}

resource "azurerm_api_management_api_operation" "redirects" {
  operation_id        = "redirects"
  api_name            = azurerm_api_management_api.platform.name
  api_management_name = azurerm_api_management.this.name
  resource_group_name = azurerm_resource_group.this.name

  display_name = "Redirects"
  method       = "GET"
  url_template = "/redirects"
}

resource "azurerm_api_management_api_policy" "platform" {
  api_name            = azurerm_api_management_api.platform.name
  api_management_name = azurerm_api_management.this.name
  resource_group_name = azurerm_resource_group.this.name

  xml_content = <<XML
<policies>
  <inbound>
    <base />

    <!-- Correlation ID -->
    <set-header name="x-correlation-id" exists-action="override">
      <value>@(context.RequestId)</value>
    </set-header>

    <!-- CORS -->
    <cors allow-credentials="${var.api_management_cors_allow_credentials}">
      <allowed-origins>
        ${join("\n", [for o in var.api_management_cors_allowed_origins : "<origin>${o}</origin>"])}
      </allowed-origins>
      <allowed-methods>
        <method>GET</method>
        <method>POST</method>
        <method>OPTIONS</method>
      </allowed-methods>
      <allowed-headers>
        <header>*</header>
      </allowed-headers>
      <expose-headers>
        <header>x-correlation-id</header>
      </expose-headers>
    </cors>

    <!-- Rate limit (per subscription/IP as APIM default) -->
    <rate-limit calls="${var.api_management_rate_limit_calls}" renewal-period="${var.api_management_rate_limit_renewal_period_seconds}" />
  </inbound>

  <backend>
    <base />
  </backend>

  <outbound>
    <base />
    <set-header name="x-correlation-id" exists-action="override">
      <value>@(context.Request.Headers.GetValueOrDefault("x-correlation-id",""))</value>
    </set-header>
  </outbound>

  <on-error>
    <base />
  </on-error>
</policies>
XML
}

resource "azurerm_communication_service" "this" {
  count = var.communication_service_enabled ? 1 : 0

  name                = substr(lower("${local.base_name}-acs"), 0, 24)
  resource_group_name = azurerm_resource_group.this.name
  data_location       = "United States"

  tags = azurerm_resource_group.this.tags
}

resource "azurerm_cdn_frontdoor_profile" "this" {
  name                = local.front_door_profile_name
  resource_group_name = azurerm_resource_group.this.name
  sku_name            = var.front_door_sku_name

  tags = azurerm_resource_group.this.tags
}

resource "azurerm_cdn_frontdoor_firewall_policy" "this" {
  count = var.front_door_waf_enabled ? 1 : 0

  name                = substr(lower("${local.base_name}-waf"), 0, 40)
  resource_group_name = azurerm_resource_group.this.name
  sku_name            = var.front_door_sku_name

  enabled = true
  mode    = var.front_door_waf_mode

  tags = azurerm_resource_group.this.tags
}

resource "azurerm_cdn_frontdoor_endpoint" "this" {
  name                     = local.front_door_endpoint_name
  cdn_frontdoor_profile_id = azurerm_cdn_frontdoor_profile.this.id

  tags = azurerm_resource_group.this.tags
}

resource "azurerm_cdn_frontdoor_custom_domain" "this" {
  count = var.front_door_custom_domain_host_name != "" ? 1 : 0

  name                     = local.front_door_custom_domain_name
  cdn_frontdoor_profile_id = azurerm_cdn_frontdoor_profile.this.id
  host_name                = var.front_door_custom_domain_host_name

  tls {
    certificate_type = "ManagedCertificate"
  }
}

locals {
  # Domains protected by security policy:
  # - Default endpoint domain (always exists)
  # - Custom domain (when configured)
  front_door_security_policy_domain_ids = concat(
    [azurerm_cdn_frontdoor_endpoint.this.id],
    var.front_door_custom_domain_host_name != "" ? [azurerm_cdn_frontdoor_custom_domain.this[0].id] : []
  )
}

resource "azurerm_cdn_frontdoor_security_policy" "this" {
  count = var.front_door_waf_enabled ? 1 : 0

  name                     = substr(lower("${local.base_name}-sec"), 0, 40)
  cdn_frontdoor_profile_id = azurerm_cdn_frontdoor_profile.this.id

  security_policies {
    firewall {
      cdn_frontdoor_firewall_policy_id = azurerm_cdn_frontdoor_firewall_policy.this[0].id

      association {
        dynamic "domain" {
          for_each = local.front_door_security_policy_domain_ids
          content {
            cdn_frontdoor_domain_id = domain.value
          }
        }

        patterns_to_match = ["/*"]
      }
    }
  }
}

resource "azurerm_cdn_frontdoor_origin_group" "this" {
  name                     = local.front_door_origin_group_name
  cdn_frontdoor_profile_id = azurerm_cdn_frontdoor_profile.this.id

  session_affinity_enabled = true

  load_balancing {
    additional_latency_in_milliseconds = 0
    sample_size                        = 4
    successful_samples_required        = 3
  }

  health_probe {
    interval_in_seconds = 100
    path                = "/"
    protocol            = "Https"
    request_type        = "HEAD"
  }
}

resource "azurerm_cdn_frontdoor_origin" "this" {
  name                          = local.front_door_origin_name
  cdn_frontdoor_origin_group_id = azurerm_cdn_frontdoor_origin_group.this.id

  enabled                        = true
  host_name                      = data.azurerm_static_web_app.this.default_host_name
  http_port                      = 80
  https_port                     = 443
  origin_host_header             = data.azurerm_static_web_app.this.default_host_name
  priority                       = 1
  weight                         = 1000
  certificate_name_check_enabled = true
}

resource "azurerm_cdn_frontdoor_rule_set" "this" {
  name                     = substr(lower("${local.base_name}-rs"), 0, 40)
  cdn_frontdoor_profile_id = azurerm_cdn_frontdoor_profile.this.id
}

resource "azurerm_cdn_frontdoor_rule" "security_headers_and_cache" {
  depends_on = [
    azurerm_cdn_frontdoor_origin_group.this,
    azurerm_cdn_frontdoor_origin.this,
  ]

  name                      = "SecurityHeadersAndCache"
  cdn_frontdoor_rule_set_id = azurerm_cdn_frontdoor_rule_set.this.id
  order                     = 1
  behavior_on_match         = "Continue"

  actions {
    response_header_action {
      header_action = "Overwrite"
      header_name   = "Strict-Transport-Security"
      value         = "max-age=31536000; includeSubDomains; preload"
    }

    response_header_action {
      header_action = "Overwrite"
      header_name   = "X-Content-Type-Options"
      value         = "nosniff"
    }

    response_header_action {
      header_action = "Overwrite"
      header_name   = "X-Frame-Options"
      value         = "SAMEORIGIN"
    }

    response_header_action {
      header_action = "Overwrite"
      header_name   = "Referrer-Policy"
      value         = "strict-origin-when-cross-origin"
    }

    route_configuration_override_action {
      forwarding_protocol           = "HttpsOnly"
      compression_enabled           = true
      query_string_caching_behavior = "IgnoreQueryString"
      cache_behavior                = "OverrideIfOriginMissing"
      cache_duration                = "1.00:00:00"
    }
  }
}

resource "azurerm_cdn_frontdoor_route" "this" {
  name                          = local.front_door_route_name
  cdn_frontdoor_endpoint_id     = azurerm_cdn_frontdoor_endpoint.this.id
  cdn_frontdoor_origin_group_id = azurerm_cdn_frontdoor_origin_group.this.id

  cdn_frontdoor_origin_ids        = [azurerm_cdn_frontdoor_origin.this.id]
  cdn_frontdoor_custom_domain_ids = var.front_door_custom_domain_host_name != "" ? [azurerm_cdn_frontdoor_custom_domain.this[0].id] : []
  cdn_frontdoor_rule_set_ids      = [azurerm_cdn_frontdoor_rule_set.this.id]

  supported_protocols    = ["Http", "Https"]
  patterns_to_match      = ["/*"]
  forwarding_protocol    = "HttpsOnly"
  link_to_default_domain = true

  https_redirect_enabled = true
}


