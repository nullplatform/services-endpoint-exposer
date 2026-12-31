# The API Management instance is a prerequisite: this module only reads it. Each service
# owns one API in it, named var.api_name, and creates it empty: the operations and their
# backends belong to the links (the link module), one application each. Products,
# subscriptions and the policies of the instance or of its products are not managed here.
data "azurerm_api_management" "this" {
  name                = var.api_management_name
  resource_group_name = var.resource_group_name
}

locals {
  gateway_url = trimsuffix(var.gateway_url != "" ? var.gateway_url : data.azurerm_api_management.this.gateway_url, "/")
}

# No operation and no backend of its own: a request that no link's operation matches is
# answered 404 by the gateway.
resource "azurerm_api_management_api" "this" {
  name                  = var.api_name
  resource_group_name   = data.azurerm_api_management.this.resource_group_name
  api_management_name   = data.azurerm_api_management.this.name
  revision              = "1"
  display_name          = var.display_name
  description           = "Managed by nullplatform (service ${var.service_id})"
  path                  = var.path
  protocols             = ["https"]
  subscription_required = var.subscription_required
}

resource "azurerm_api_management_product_api" "this" {
  count = var.product_id != "" ? 1 : 0

  api_name            = azurerm_api_management_api.this.name
  product_id          = var.product_id
  resource_group_name = azurerm_api_management_api.this.resource_group_name
  api_management_name = azurerm_api_management_api.this.api_management_name
}
