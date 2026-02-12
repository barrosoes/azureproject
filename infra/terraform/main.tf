locals {
  base_name = "${var.project}-${var.tenant}-${var.environment}"
  rg_name   = var.resource_group_name != "" ? var.resource_group_name : "${local.base_name}-rg"
}

module "platform" {
  source = "./modules/platform"

  project     = var.project
  tenant      = var.tenant
  environment = var.environment
  location    = var.location

  resource_group_name = local.rg_name

  storage_account_name               = var.storage_account_name
  key_vault_name                     = var.key_vault_name
  key_vault_purge_protection_enabled = var.key_vault_purge_protection_enabled

  static_web_app_name     = var.static_web_app_name
  static_web_app_sku_tier = var.static_web_app_sku_tier
  static_web_app_sku_size = var.static_web_app_sku_size

  front_door_sku_name                          = var.front_door_sku_name
  front_door_custom_domain_host_name           = var.front_door_custom_domain_host_name
  front_door_custom_domain_tls_minimum_version = var.front_door_custom_domain_tls_minimum_version
  front_door_waf_enabled                       = var.front_door_waf_enabled
  front_door_waf_mode                          = var.front_door_waf_mode

  api_management_publisher_name                    = var.api_management_publisher_name
  api_management_publisher_email                   = var.api_management_publisher_email
  api_management_sku_name                          = var.api_management_sku_name
  api_management_cors_allowed_origins              = var.api_management_cors_allowed_origins
  api_management_rate_limit_calls                  = var.api_management_rate_limit_calls
  api_management_rate_limit_renewal_period_seconds = var.api_management_rate_limit_renewal_period_seconds
  api_management_cors_allow_credentials            = var.api_management_cors_allow_credentials

  function_plan_sku_name = var.function_plan_sku_name

  communication_service_enabled = var.communication_service_enabled
}

