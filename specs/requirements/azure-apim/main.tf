################################################################################
# endpoint-exposer service, INGRESS_TYPE=azure-apim — Azure permissions of the worker
#
# The worker publishes APIs in one existing API Management instance: it reads
# the instance, manages APIs (with their operations and policies) and backends,
# and adds APIs to products that already exist. This module creates a custom
# role with exactly those rights and assigns it to the worker's identity on
# that instance only (created by identity.tf for workload identity, or given as
# principal_id); plus, when the OpenTofu state lives in Azure, Storage Blob Data
# Contributor on its container. Nothing at subscription level: the service does
# not register resource providers.
#
# The role cannot change the instance, its products, its subscriptions or their
# keys, its named values, its certificates or its global policy.
#
# The caller configures the azurerm provider with an identity that can create
# role definitions on the instance's resource group and role assignments on the
# instance (Owner or User Access Administrator on the resource group).
################################################################################

locals {
  api_management_parts = split("/", var.api_management_id)
  api_management_name  = element(local.api_management_parts, length(local.api_management_parts) - 1)
  # Custom roles are assignable at management group, subscription or resource group
  # level: the role is defined on the instance's resource group and assigned on the
  # instance alone.
  resource_group_id = join("/", slice(local.api_management_parts, 0, 5))
  role_name         = coalesce(var.role_name, "nullplatform-endpoint-exposer-${local.api_management_name}")
}

resource "azurerm_role_definition" "api_management" {
  name        = local.role_name
  scope       = local.resource_group_id
  description = "nullplatform endpoint-exposer service: publish APIs, operations and backends in API Management instance ${local.api_management_name}."

  permissions {
    actions = [
      "Microsoft.ApiManagement/service/read",
      # The API with its operations, its policies, its schemas and the result of an import.
      "Microsoft.ApiManagement/service/apis/*",
      "Microsoft.ApiManagement/service/backends/read",
      "Microsoft.ApiManagement/service/backends/write",
      "Microsoft.ApiManagement/service/backends/delete",
      "Microsoft.ApiManagement/service/products/read",
      "Microsoft.ApiManagement/service/products/apis/read",
      "Microsoft.ApiManagement/service/products/apis/write",
      "Microsoft.ApiManagement/service/products/apis/delete",
    ]
    not_actions = []
  }

  assignable_scopes = [local.resource_group_id]
}

resource "azurerm_role_assignment" "api_management" {
  scope              = var.api_management_id
  role_definition_id = azurerm_role_definition.api_management.role_definition_resource_id
  principal_id       = local.principal_id
  principal_type     = var.principal_type

  depends_on = [terraform_data.identity_choice]
}

resource "azurerm_role_assignment" "tfstate" {
  count = var.tfstate_container_id == null ? 0 : 1

  scope                = var.tfstate_container_id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = local.principal_id
  principal_type       = var.principal_type

  depends_on = [terraform_data.identity_choice]
}
