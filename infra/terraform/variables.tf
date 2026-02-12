variable "project" {
  type        = string
  description = "Short project identifier (e.g., azp)."
}

variable "tenant" {
  type        = string
  description = "Tenant identifier (kebab-case), e.g., example-practice."
}

variable "environment" {
  type        = string
  description = "Environment name: dev | stage | prod."
  validation {
    condition     = contains(["dev", "stage", "prod"], var.environment)
    error_message = "environment must be one of: dev, stage, prod."
  }
}

variable "location" {
  type        = string
  description = "Azure region, e.g., eastus."
}

variable "resource_group_name" {
  type        = string
  description = "Optional explicit RG name; if empty it will be computed."
  default     = ""
}

variable "storage_account_name" {
  type        = string
  description = "Optional explicit Storage Account name; if empty it will be computed."
  default     = ""
}

variable "key_vault_name" {
  type        = string
  description = "Optional explicit Key Vault name; if empty it will be computed."
  default     = ""
}

variable "key_vault_purge_protection_enabled" {
  type        = bool
  description = "Enable purge protection (recommended for prod)."
  default     = false
}

variable "static_web_app_name" {
  type        = string
  description = "Optional explicit Azure Static Web App name; if empty it will be computed."
  default     = ""
}

variable "static_web_app_sku_tier" {
  type        = string
  description = "Static Web App SKU tier: Free | Standard."
  default     = "Free"
  validation {
    condition     = contains(["Free", "Standard"], var.static_web_app_sku_tier)
    error_message = "static_web_app_sku_tier must be Free or Standard."
  }
}

variable "static_web_app_sku_size" {
  type        = string
  description = "Static Web App SKU size: Free | Standard."
  default     = "Free"
  validation {
    condition     = contains(["Free", "Standard"], var.static_web_app_sku_size)
    error_message = "static_web_app_sku_size must be Free or Standard."
  }
}

variable "front_door_sku_name" {
  type        = string
  description = "Azure Front Door SKU: Standard_AzureFrontDoor | Premium_AzureFrontDoor."
  default     = "Standard_AzureFrontDoor"
  validation {
    condition     = contains(["Standard_AzureFrontDoor", "Premium_AzureFrontDoor"], var.front_door_sku_name)
    error_message = "front_door_sku_name must be Standard_AzureFrontDoor or Premium_AzureFrontDoor."
  }
}

variable "front_door_custom_domain_host_name" {
  type        = string
  description = "Optional custom domain hostname for Front Door (e.g., site.example.com). If empty, no custom domain will be created."
  default     = ""
}

variable "front_door_custom_domain_tls_minimum_version" {
  type        = string
  description = "Minimum TLS version for custom domain."
  default     = "TLS12"
}

variable "front_door_waf_enabled" {
  type        = bool
  description = "Whether to enable a baseline WAF policy for Front Door."
  default     = true
}

variable "front_door_waf_mode" {
  type        = string
  description = "WAF mode: Detection | Prevention."
  default     = "Detection"
  validation {
    condition     = contains(["Detection", "Prevention"], var.front_door_waf_mode)
    error_message = "front_door_waf_mode must be Detection or Prevention."
  }
}

variable "api_management_publisher_name" {
  type        = string
  description = "APIM publisher name."
  default     = "Platform Admin"
}

variable "api_management_publisher_email" {
  type        = string
  description = "APIM publisher email."
  default     = "admin@example.com"
}

variable "api_management_sku_name" {
  type        = string
  description = "APIM SKU name (e.g., Developer_1, Consumption_0, Premium_1)."
  default     = "Developer_1"
}

variable "api_management_cors_allowed_origins" {
  type        = list(string)
  description = "CORS allowed origins for APIM."
  default     = ["https://site.platformengineering.com.br"]
}

variable "api_management_rate_limit_calls" {
  type        = number
  description = "Rate limit: number of calls per renewal period."
  default     = 300
}

variable "api_management_rate_limit_renewal_period_seconds" {
  type        = number
  description = "Rate limit renewal period in seconds."
  default     = 60
}

variable "api_management_cors_allow_credentials" {
  type        = bool
  description = "CORS allow-credentials."
  default     = false
}

variable "function_plan_sku_name" {
  type        = string
  description = "Functions service plan SKU (e.g., Y1 for consumption)."
  default     = "Y1"
}

variable "communication_service_enabled" {
  type        = bool
  description = "Whether to provision Azure Communication Services."
  default     = false
}

