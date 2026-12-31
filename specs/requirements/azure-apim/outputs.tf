output "role_definition_id" {
  description = "Resource id of the custom role, defined on the instance's resource group."
  value       = azurerm_role_definition.api_management.role_definition_resource_id
}

output "role_name" {
  description = "Name of the custom role."
  value       = azurerm_role_definition.api_management.name
}

output "role_assignment_ids" {
  description = "Ids of the role assignments made to the worker's identity: the custom role on the API Management instance, and the tfstate container one when tfstate_container_id is set."
  value = compact([
    azurerm_role_assignment.api_management.id,
    try(azurerm_role_assignment.tfstate[0].id, ""),
  ])
}

output "principal_id" {
  description = "Object id the roles were assigned to: the created managed identity's, or principal_id."
  value       = local.principal_id
}

output "workload_identity" {
  description = "The created managed identity (null without workload_identity): its client_id, principal_id, id and the ServiceAccount it is federated with."
  value = local.workload_identity == null ? null : {
    client_id            = azurerm_user_assigned_identity.worker[0].client_id
    principal_id         = azurerm_user_assigned_identity.worker[0].principal_id
    id                   = azurerm_user_assigned_identity.worker[0].id
    tenant_id            = azurerm_user_assigned_identity.worker[0].tenant_id
    service_account_name = local.service_account_name
  }
}

output "worker_service_account" {
  description = "The entry for tofu-modules' nullplatform/agent worker_service_accounts (null without workload_identity): runs the package's worker with the federated ServiceAccount and labels its pod for workload identity."
  value = local.workload_identity == null ? null : {
    name            = local.service_account_name
    packages        = [var.package_slug]
    azure_client_id = azurerm_user_assigned_identity.worker[0].client_id
    # The worker only calls Azure: keep the Kubernetes RBAC the agent grants a
    # ServiceAccount inside the worker namespace instead of cluster-wide.
    scope = "namespace"
  }
}
