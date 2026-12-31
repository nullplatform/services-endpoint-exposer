output "api_id" {
  description = "Azure resource id of the API"
  value       = azurerm_api_management_api.this.id
}

output "gateway_url" {
  description = "Base URL of the gateway the API answers on"
  value       = local.gateway_url
}

output "api_url" {
  description = "Public URL of the API: the gateway URL and the API's path"
  value       = "${local.gateway_url}/${var.path}"
}
