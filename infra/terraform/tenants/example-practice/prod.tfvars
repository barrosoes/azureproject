project     = "azp"
tenant      = "example-practice"
environment = "prod"
location    = "eastus"

key_vault_purge_protection_enabled = true

# Recommended defaults for a prod environment
static_web_app_sku_tier = "Standard"
static_web_app_sku_size = "Standard"

front_door_sku_name                = "Premium_AzureFrontDoor"
front_door_custom_domain_host_name = "site.platformengineering.com.br"
front_door_waf_mode                = "Prevention"

# NOTE: Replace with your organization's real publisher details
api_management_sku_name        = "Developer_1"
api_management_publisher_name  = "Platform Admin"
api_management_publisher_email = "admin@example.com"

function_plan_sku_name = "Y1"

# Optional
communication_service_enabled = true

