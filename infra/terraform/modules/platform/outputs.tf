output "resource_group_name" {
  value       = azurerm_resource_group.this.name
  description = "Resource group name."
}

output "storage_account_name" {
  value       = azurerm_storage_account.this.name
  description = "Storage account name (includes Table Storage for redirects)."
}

output "key_vault_name" {
  value       = azurerm_key_vault.this.name
  description = "Key Vault name."
}

output "log_analytics_workspace_id" {
  value       = azurerm_log_analytics_workspace.this.id
  description = "Log Analytics workspace id."
}

output "application_insights_connection_string" {
  value       = azurerm_application_insights.this.connection_string
  description = "Application Insights connection string."
  sensitive   = true
}

output "static_web_app_name" {
  value       = azurerm_static_web_app.this.name
  description = "Static Web App name."
}

output "static_web_app_default_host_name" {
  value       = data.azurerm_static_web_app.this.default_host_name
  description = "Static Web App default hostname."
}

output "function_app_name" {
  value       = azurerm_linux_function_app.this.name
  description = "Azure Functions app name."
}

output "function_default_hostname" {
  value       = azurerm_linux_function_app.this.default_hostname
  description = "Azure Functions default hostname."
}

output "api_management_name" {
  value       = azurerm_api_management.this.name
  description = "API Management service name."
}

output "communication_service_id" {
  value       = var.communication_service_enabled ? azurerm_communication_service.this[0].id : null
  description = "Azure Communication Services resource id (if enabled)."
}

output "front_door_endpoint_host_name" {
  value       = azurerm_cdn_frontdoor_endpoint.this.host_name
  description = "Azure Front Door endpoint hostname."
}

output "front_door_waf_policy_id" {
  value       = var.front_door_waf_enabled ? azurerm_cdn_frontdoor_firewall_policy.this[0].id : null
  description = "Front Door WAF policy id (if enabled)."
}

output "front_door_custom_domain_host_name" {
  value       = var.front_door_custom_domain_host_name
  description = "Front Door custom domain hostname (if configured)."
}

output "front_door_custom_domain_validation_txt_name" {
  value       = var.front_door_custom_domain_host_name != "" ? "_dnsauth.${var.front_door_custom_domain_host_name}" : ""
  description = "DNS TXT record name for Front Door domain validation (create this in Cloudflare)."
}

output "front_door_custom_domain_validation_token" {
  value       = var.front_door_custom_domain_host_name != "" ? azurerm_cdn_frontdoor_custom_domain.this[0].validation_token : ""
  description = "DNS TXT record value (token) for Front Door domain validation (create this in Cloudflare)."
}

output "front_door_custom_domain_cname_target" {
  value       = azurerm_cdn_frontdoor_endpoint.this.host_name
  description = "DNS CNAME target for your custom domain (point site -> this hostname)."
}

