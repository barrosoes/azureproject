output "resource_group_name" {
  value       = module.platform.resource_group_name
  description = "Resource group name for the tenant/environment."
}

output "storage_account_name" {
  value       = module.platform.storage_account_name
  description = "Storage account name (includes Table Storage for redirects)."
}

output "key_vault_name" {
  value       = module.platform.key_vault_name
  description = "Key Vault name."
}

output "log_analytics_workspace_id" {
  value       = module.platform.log_analytics_workspace_id
  description = "Log Analytics workspace id."
}

output "application_insights_connection_string" {
  value       = module.platform.application_insights_connection_string
  description = "Application Insights connection string."
  sensitive   = true
}

output "static_web_app_name" {
  value       = module.platform.static_web_app_name
  description = "Static Web App name."
}

output "static_web_app_default_host_name" {
  value       = module.platform.static_web_app_default_host_name
  description = "Static Web App default hostname."
}

output "function_app_name" {
  value       = module.platform.function_app_name
  description = "Azure Functions app name."
}

output "function_default_hostname" {
  value       = module.platform.function_default_hostname
  description = "Azure Functions default hostname."
}

output "api_management_name" {
  value       = module.platform.api_management_name
  description = "API Management service name."
}

output "communication_service_id" {
  value       = module.platform.communication_service_id
  description = "Azure Communication Services resource id (if enabled)."
}

output "front_door_endpoint_host_name" {
  value       = module.platform.front_door_endpoint_host_name
  description = "Azure Front Door endpoint hostname."
}

output "front_door_custom_domain_host_name" {
  value       = module.platform.front_door_custom_domain_host_name
  description = "Front Door custom domain hostname (if configured)."
}

output "front_door_custom_domain_validation_txt_name" {
  value       = module.platform.front_door_custom_domain_validation_txt_name
  description = "DNS TXT record name for Front Door domain validation (create this in Cloudflare)."
}

output "front_door_custom_domain_validation_token" {
  value       = module.platform.front_door_custom_domain_validation_token
  description = "DNS TXT record value (token) for Front Door domain validation (create this in Cloudflare)."
  sensitive   = true
}

output "front_door_custom_domain_cname_target" {
  value       = module.platform.front_door_custom_domain_cname_target
  description = "DNS CNAME target for your custom domain (point site -> this hostname)."
}

